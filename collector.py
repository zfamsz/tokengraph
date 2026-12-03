#!/usr/bin/env python3
"""TokenGraph snapshot collector (Python standard library only).

Fetches REAL Solana token data and writes the snapshot the demo runs on:

    python3 collector.py --mints <MINT...> [--data-dir data]

Outputs (in --data-dir):
    tokens.json   one entry per token (RugCheck report + RPC confirmation)
    seed.cypher   Cypher to build data/graph.rl (see README for the build)
    raw/          raw RugCheck reports, kept as provenance evidence
    PROVENANCE.md gets a dated run block appended

Sources (no API key needed):
    RugCheck API  GET https://api.rugcheck.xyz/v1/tokens/{mint}/report
                  GET https://api.rugcheck.xyz/v1/tokens/{mint}/report/summary
                  — primary source: risk score, risks, mint/freeze authority,
                    creator, top holders, markets + LP data.
    Solana RPC    getTokenSupply only, to confirm the supply RugCheck reports.
                  Endpoints tried in order (SOLANA_RPC_URL first if set):
                  mainnet-beta, Tatum gateway. MagicBlock returns 403 and
                  is not tried. getTokenLargestAccounts fails on every
                  public RPC tried (429 / upstream errors), so top holders
                  come from RugCheck only — never invented.

Honesty rules (same as the committed 2026-12-03 snapshot):
    * RugCheck creator is null for most established tokens -> NO
      DEPLOYED_BY edges are created. Inventing a deployer is forbidden.
    * RugCheck provides no creation date -> createdAt stays null.
    * Supply uses the RugCheck number; the RPC value is recorded and any
      difference is logged in PROVENANCE.md, not silently "fixed".
    * Markets per token = top 3 by lp.lpLockedUSD. PROVIDES_LIQUIDITY is
      only created where RugCheck returns lp.holders data.
    * A token RugCheck cannot report on (HTTP 400/404) is SKIPPED with a
      warning — never replaced by dummy data.

After collecting, rebuild the store and the static snapshot:
    relate -d data/graph.rl < data/seed.cypher
    python3 build_snapshot.py
"""

import argparse
import datetime
import json
import os
import sys
import time
import urllib.error
import urllib.request

RUGCHECK = "https://api.rugcheck.xyz/v1/tokens"

# Public Solana RPC endpoints for getTokenSupply (no key needed).
# SOLANA_RPC_URL, if set, is tried first.
DEFAULT_RPC_URLS = [
    "https://api.mainnet-beta.solana.com",
    "https://solana-mainnet.gateway.tatum.io",
]

USER_AGENT = "TokenGraph-collector/1.0 (+https://github.com/zfamsz/tokengraph)"
SLEEP_BETWEEN_CALLS = 0.6


def fetch_json(url, timeout=20, attempts=3):
    """GET a JSON URL with retries on 429/5xx. Raises on final failure."""
    last_error = None
    for attempt in range(1, attempts + 1):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except urllib.error.HTTPError as e:
            last_error = "HTTP %d for %s" % (e.code, url)
            if e.code == 429:
                wait = 5 * attempt
                print("  429 — waiting %ds before retry %d/%d" % (wait, attempt, attempts))
                time.sleep(wait)
                continue
            raise RuntimeError(last_error) from e
        except (urllib.error.URLError, TimeoutError) as e:
            last_error = "%s for %s" % (e, url)
            time.sleep(2 * attempt)
    raise RuntimeError(last_error or "fetch failed: %s" % url)


def rpc_get_token_supply(mint, urls):
    """getTokenSupply from the first RPC that answers. Returns a dict or None."""
    for url in urls:
        body = json.dumps({
            "jsonrpc": "2.0", "id": 1, "method": "getTokenSupply",
            "params": [mint],
        }).encode("utf-8")
        try:
            req = urllib.request.Request(
                url, data=body,
                headers={"Content-Type": "application/json", "User-Agent": USER_AGENT},
            )
            with urllib.request.urlopen(req, timeout=20) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            value = (data.get("result") or {}).get("value") or {}
            if value.get("amount") is not None:
                return {
                    "amount": int(value["amount"]),
                    "decimals": value.get("decimals"),
                    "endpoint": url,
                }
        except Exception as e:  # noqa: BLE001 — try the next endpoint
            print("  RPC %s failed: %s" % (url, e))
        time.sleep(SLEEP_BETWEEN_CALLS)
    return None


def verdict_for(normalised):
    """Preliminary verdict from the RugCheck normalised score alone.

    This is the collector's rough label, NOT the TokenGraph score:
    vet.py re-scores every token from the graph (holders, LP, deployer,
    cluster, authorities). Bands: <=10 SAFE, <=60 CAUTION, else HIGH RISK.
    """
    if normalised <= 10:
        return "SAFE"
    if normalised <= 60:
        return "CAUTION"
    return "HIGH RISK"


def verdict_reason(token):
    """One honest sentence: why this preliminary verdict."""
    rc = token["rugcheck"]
    bits = ["RugCheck normalised score %d" % rc["scoreNormalised"]]
    dangers = [r["name"] for r in rc["risks"] if r.get("level") == "danger"]
    warns = [r["name"] for r in rc["risks"] if r.get("level") == "warn"]
    if dangers:
        bits.append("danger: " + ", ".join(dangers))
    if warns:
        bits.append("warn: " + ", ".join(warns))
    if token["mintAuthority"] is None and token["freezeAuthority"] is None:
        bits.append("mint and freeze authorities revoked")
    else:
        if token["mintAuthority"]:
            bits.append("mint authority still active")
        if token["freezeAuthority"]:
            bits.append("freeze authority still active")
    bits.append("top-10 holders %.2f%% of supply" % token["top10Pct"])
    bits.append("aggregate LP locked %.2f%%" % rc["lpLockedPctSummary"])
    return "; ".join(bits) + "."


def collect_token(mint, rpc_urls, raw_dir):
    """Fetch one token. Returns (token_dict, notes) or raises RuntimeError."""
    print("Fetching %s ..." % mint)
    report = fetch_json("%s/%s/report" % (RUGCHECK, mint))
    time.sleep(SLEEP_BETWEEN_CALLS)
    try:
        summary = fetch_json("%s/%s/report/summary" % (RUGCHECK, mint))
    except Exception as e:  # noqa: BLE001 — summary is nice-to-have
        print("  summary failed (%s); using report values" % e)
        summary = {}
    time.sleep(SLEEP_BETWEEN_CALLS)

    token_meta = report.get("tokenMeta") or {}
    token_info = report.get("token") or {}
    symbol = token_meta.get("symbol") or report.get("symbol") or "UNKNOWN"
    name = token_meta.get("name") or symbol
    normalised = int(summary.get("score_normalised")
                     if summary.get("score_normalised") is not None
                     else (report.get("score_normalised") or 0))
    raw_score = int(summary.get("score")
                    if summary.get("score") is not None
                    else (report.get("score") or 0))

    # Top holders: top 10 of the (up to 20) RugCheck returns.
    holders = []
    for h in (report.get("topHolders") or [])[:10]:
        holders.append({
            "address": h["address"],          # token account
            "owner": h.get("owner"),          # wallet — the graph node
            "pct": float(h.get("pct") or 0),
            "amount": int(h.get("amount") or 0),
            "uiAmount": h.get("uiAmount"),
        })
    top10_pct = round(sum(h["pct"] for h in holders), 6)

    # Markets: top 3 by lpLockedUSD; lp holder = top lp.holders entry.
    markets = []
    for m in (report.get("markets") or []):
        lp = m.get("lp") or {}
        markets.append({
            "address": m.get("pubkey"),
            "dex": (m.get("marketType") or "unknown").lower(),
            "lpLocked": lp.get("lpLocked"),
            "lpLockedPct": lp.get("lpLockedPct"),
            "lpLockedUSD": lp.get("lpLockedUSD"),
            "lpHolder": (
                {"address": (lp.get("holders") or [{}])[0].get("address"),
                 "pct": (lp.get("holders") or [{}])[0].get("pct")}
                if (lp.get("holders") or [{}])[0].get("address") else None
            ),
        })
    markets.sort(key=lambda x: (x["lpLockedUSD"] or 0), reverse=True)
    markets = markets[:3]

    token = {
        "mint": mint,
        "symbol": symbol,
        "name": name,
        "createdAt": None,  # RugCheck provides no creation date
        "supply": int(token_info.get("supply") or 0),
        "decimals": token_info.get("decimals"),
        "verdict": verdict_for(normalised),
        "verdictReason": "",
        "rugcheck": {
            "score": raw_score,
            "scoreNormalised": normalised,
            "risks": report.get("risks") or [],
            "lpLockedPctSummary": summary.get("lpLockedPct"),
        },
        "mintAuthority": token_info.get("mintAuthority"),
        "freezeAuthority": token_info.get("freezeAuthority"),
        "creator": report.get("creator"),  # null for most tokens — see header
        "topHolders": holders,
        "top10Pct": top10_pct,
        "markets": markets,
        "source": {
            "score/risks": "RugCheck GET /v1/tokens/{mint}/report and /report/summary",
            "supply": "RugCheck /report token.supply; confirmed by Solana RPC getTokenSupply",
            "topHolders": "RugCheck /report topHolders (top 10 of 20 returned)",
            "markets": "RugCheck /report markets; top 3 by lp.lpLockedUSD",
            "creator": "RugCheck /report creator field (null for most tokens)",
            "createdAt": "not provided by RugCheck; not fetched from any other source (null)",
        },
        "fetchedAt": datetime.datetime.now(datetime.timezone.utc)
                     .isoformat().replace("+00:00", "Z"),
    }
    token["verdictReason"] = verdict_reason(token)

    # Save raw evidence.
    slug = symbol.lower()
    with open(os.path.join(raw_dir, "%s-report.json" % slug), "w") as f:
        json.dump(report, f)
    with open(os.path.join(raw_dir, "%s-summary.json" % slug), "w") as f:
        json.dump(summary, f)

    # RPC confirmation of supply.
    notes = []
    rpc = rpc_get_token_supply(mint, rpc_urls)
    if rpc is None:
        notes.append("RPC getTokenSupply failed on all endpoints — supply is RugCheck-only")
    else:
        if rpc["amount"] != token["supply"]:
            diff = rpc["amount"] - token["supply"]
            notes.append(
                "supply RugCheck vs RPC differs by %d raw units (RugCheck %d, RPC %d via %s)"
                % (diff, token["supply"], rpc["amount"], rpc["endpoint"]))
        else:
            notes.append("supply confirmed identical by RPC (%s)" % rpc["endpoint"])
    print("  %s: %s (RugCheck %d), top-10 %.2f%%" %
          (symbol, token["verdict"], normalised, top10_pct))
    for n in notes:
        print("  note: %s" % n)
    return token, notes


def cy_str(value):
    """Cypher string literal (single-quoted, escaped)."""
    if value is None:
        return "null"
    return "'" + str(value).replace("\\", "\\\\").replace("'", "\\'") + "'"


def cy_num(value):
    if value is None:
        return "null"
    if isinstance(value, float):
        return repr(value)
    return str(value)


def build_seed(tokens, fetched_at):
    """Render seed.cypher in the same shape as the committed snapshot."""
    lines = [
        "// TokenGraph seed — Neo4j (Relate by Neo4j hackathon)",
        "// Generated from real RugCheck reports + Solana RPC reads, fetched %s." % fetched_at,
        "// Sources: https://api.rugcheck.xyz/v1/tokens/{mint}/report (+ /report/summary);",
        "//   Solana RPC getTokenSupply (mainnet-beta + Tatum gateway).",
        "// NOTE: RugCheck returned creator=null for most tokens, so no DEPLOYED_BY",
        "// relationships are created here. Do NOT invent a deployer address.",
        "// Wallet nodes use the holder OWNER address from RugCheck topHolders",
        "// (topHolders[].address is the token account, .owner is the wallet).",
        "// HOLDS pct/amount are aggregated per owner wallet within each token's top 10.",
        "// PROVIDES_LIQUIDITY is only created where RugCheck returned lp.holders data.",
        "// SHARES_HOLDER_WITH is created in both directions (the relation is symmetric).",
        "",
    ]
    for t in tokens:
        lines.append(
            "CREATE (:Token {mint: %s, symbol: %s, name: %s, createdAt: null, "
            "supply: %s, riskScore: %d, mintAuthority: %s, freezeAuthority: %s});"
            % (cy_str(t["mint"]), cy_str(t["symbol"]), cy_str(t["name"]),
               cy_num(t["supply"]), t["rugcheck"]["scoreNormalised"],
               cy_str(t["mintAuthority"]), cy_str(t["freezeAuthority"])))

    # Wallets: top-holder owners + top LP holders (kind lp wins over holder).
    wallets = {}
    for t in tokens:
        for h in t["topHolders"]:
            if h.get("owner"):
                wallets.setdefault(h["owner"], "holder")
        for m in t["markets"]:
            if m.get("lpHolder"):
                wallets[m["lpHolder"]["address"]] = "lp"
    lines.append("")
    lines.append("// --- Wallets (top-10 holder owners + top LP holders) ---")
    for address in sorted(wallets):
        lines.append("MERGE (w:Wallet {address: %s}) ON CREATE SET w.kind = %s;"
                     % (cy_str(address), cy_str(wallets[address])))

    lines.append("")
    lines.append("// --- Pools ---")
    for t in tokens:
        for m in t["markets"]:
            lines.append("CREATE (:Pool {address: %s, dex: %s, lpLockedPct: %s});"
                         % (cy_str(m["address"]), cy_str(m["dex"]), cy_num(m["lpLockedPct"])))

    lines.append("")
    lines.append("// --- POOL_FOR ---")
    for t in tokens:
        for m in t["markets"]:
            lines.append(
                "MATCH (p:Pool {address: %s}), (t:Token {mint: %s}) CREATE (p)-[:POOL_FOR]->(t);"
                % (cy_str(m["address"]), cy_str(t["mint"])))

    # HOLDS aggregated per owner wallet (one owner can hold via several accounts).
    lines.append("")
    lines.append("// --- HOLDS (aggregated per owner wallet, top 10 owners per token) ---")
    n_holds = 0
    for t in tokens:
        agg = {}
        for h in t["topHolders"]:
            owner = h.get("owner")
            if not owner:
                continue
            a = agg.setdefault(owner, {"pct": 0.0, "amount": 0})
            a["pct"] += h["pct"]
            a["amount"] += h["amount"]
        for owner, a in sorted(agg.items(), key=lambda kv: -kv[1]["pct"]):
            lines.append(
                "MATCH (w:Wallet {address: %s}), (t:Token {mint: %s}) "
                "CREATE (w)-[:HOLDS {pct: %s, amount: %d}]->(t);"
                % (cy_str(owner), cy_str(t["mint"]), repr(round(a["pct"], 6)), a["amount"]))
            n_holds += 1

    lines.append("")
    lines.append("// --- PROVIDES_LIQUIDITY (top LP holder per pool, only where RugCheck gave lp.holders) ---")
    n_lp = 0
    for t in tokens:
        for m in t["markets"]:
            if m.get("lpHolder") and m["lpHolder"].get("pct") is not None:
                lines.append(
                    "MATCH (w:Wallet {address: %s}), (p:Pool {address: %s}) "
                    "CREATE (w)-[:PROVIDES_LIQUIDITY {pct: %s}]->(p);"
                    % (cy_str(m["lpHolder"]["address"]), cy_str(m["address"]),
                       repr(m["lpHolder"]["pct"])))
                n_lp += 1

    # SHARES_HOLDER_WITH: wallets holding >5% in BOTH tokens of a pair.
    lines.append("")
    lines.append("// --- SHARES_HOLDER_WITH (owners holding >5% in BOTH tokens) ---")
    by_mint = {}
    for t in tokens:
        by_mint[t["mint"]] = {}
        for h in t["topHolders"]:
            if h.get("owner"):
                by_mint[t["mint"]][h["owner"]] = by_mint[t["mint"]].get(h["owner"], 0) + h["pct"]
    n_shared = 0
    for i, a in enumerate(tokens):
        for b in tokens[i + 1:]:
            shared = [w for w in by_mint[a["mint"]]
                      if by_mint[a["mint"]].get(w, 0) > 5
                      and by_mint[b["mint"]].get(w, 0) > 5]
            if not shared:
                continue
            lines.append("// %s and %s share %d wallet(s) above 5%% in each token:"
                         % (a["symbol"], b["symbol"], len(shared)))
            for w in shared:
                lines.append("//   %s (%s %.2f%%, %s %.2f%%)"
                             % (w, a["symbol"], by_mint[a["mint"]][w],
                                b["symbol"], by_mint[b["mint"]][w]))
            lines.append(
                "MATCH (a:Token {mint: %s}), (b:Token {mint: %s}) "
                "CREATE (a)-[:SHARES_HOLDER_WITH {wallets: %d}]->(b);"
                % (cy_str(a["mint"]), cy_str(b["mint"]), len(shared)))
            lines.append(
                "MATCH (a:Token {mint: %s}), (b:Token {mint: %s}) "
                "CREATE (b)-[:SHARES_HOLDER_WITH {wallets: %d}]->(a);"
                % (cy_str(a["mint"]), cy_str(b["mint"]), len(shared)))
            n_shared += 1
    # The file must end with a real statement: a trailing comment-only or
    # empty chunk makes `relate query` fail with "empty query part"
    # (exit 6) even though all real statements committed.
    while lines and (not lines[-1].strip() or lines[-1].strip().startswith("//")):
        lines.pop()
    return "\n".join(lines) + "\n", n_holds, n_lp, n_shared


def main(argv=None):
    parser = argparse.ArgumentParser(description="Collect a real TokenGraph snapshot.")
    parser.add_argument("--mints", nargs="+", required=True,
                        help="Solana token mint addresses to collect")
    parser.add_argument("--data-dir", default=os.path.join(
        os.path.dirname(os.path.abspath(__file__)), "data"),
        help="Directory for tokens.json / seed.cypher / raw / PROVENANCE.md")
    args = parser.parse_args(argv)

    rpc_urls = []
    if os.environ.get("SOLANA_RPC_URL"):
        rpc_urls.append(os.environ["SOLANA_RPC_URL"])
    rpc_urls += DEFAULT_RPC_URLS

    raw_dir = os.path.join(args.data_dir, "raw")
    os.makedirs(raw_dir, exist_ok=True)

    tokens, all_notes = [], {}
    for mint in args.mints:
        try:
            token, notes = collect_token(mint, rpc_urls, raw_dir)
        except Exception as e:  # noqa: BLE001 — one bad token must not kill the run
            print("SKIPPED %s: %s" % (mint, e))
            continue
        tokens.append(token)
        all_notes[token["symbol"]] = notes
        time.sleep(SLEEP_BETWEEN_CALLS)

    if not tokens:
        print("No tokens collected — nothing written.", file=sys.stderr)
        return 1

    fetched_at = datetime.datetime.now(datetime.timezone.utc).isoformat().replace("+00:00", "Z")
    with open(os.path.join(args.data_dir, "tokens.json"), "w") as f:
        json.dump(tokens, f, indent=2)
    seed, n_holds, n_lp, n_shared = build_seed(tokens, fetched_at)
    with open(os.path.join(args.data_dir, "seed.cypher"), "w") as f:
        f.write(seed)

    # Append a dated run block to PROVENANCE.md.
    prov_path = os.path.join(args.data_dir, "PROVENANCE.md")
    spread = {}
    for t in tokens:
        spread[t["verdict"]] = spread.get(t["verdict"], 0) + 1
    block = [
        "",
        "## Collector run — %s" % fetched_at,
        "",
        "Collected with `collector.py --mints %s`." % " ".join(args.mints),
        "Tokens: %d (%s). HOLDS edges: %d, PROVIDES_LIQUIDITY: %d, "
        "SHARES_HOLDER_WITH pairs: %d." % (
            len(tokens),
            ", ".join("%s %d" % kv for kv in sorted(spread.items())),
            n_holds, n_lp, n_shared),
        "",
    ]
    for t in tokens:
        block.append("- **%s** (%s): RugCheck normalised %d, top-10 %.2f%%. %s"
                     % (t["symbol"], t["verdict"], t["rugcheck"]["scoreNormalised"],
                        t["top10Pct"],
                        "; ".join(all_notes.get(t["symbol"], [])) or "no notes"))
    block.append("")
    with open(prov_path, "a") as f:
        f.write("\n".join(block))

    print("\nWrote %d tokens to %s (tokens.json + seed.cypher + raw/)."
          % (len(tokens), args.data_dir))
    print("Next: relate -d data/graph.rl < data/seed.cypher && python3 build_snapshot.py")
    return 0


if __name__ == "__main__":
    sys.exit(main())
