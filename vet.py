#!/usr/bin/env python3
"""TokenGraph — vet a Solana token from its relationship graph.

Usage:
    python3 vet.py <mint> [--db data/graph.rl] [--json]
    python3 vet.py --symbol BONK [--db data/graph.rl] [--json]

The verdict is computed ONLY from Cypher queries run against the Relate
graph store (data/graph.rl) — see queries.cypher for the exact queries.
No network access, no API key needed: the snapshot store is committed
in the repo. Live refresh is a separate step (collector.py).

Scoring (start at 100, deduct; clamp 0-100):
  * Liquidity lock:  >=90% locked: 0 | 50-89%: -10 | 1-49%: -20
                     0% locked: -25 | no pool data: -10
  * Top-10 holder concentration: <=30%: 0 | 31-50%: -10 | 51-70%: -20 | >70%: -30
  * Deployer history: each other token by the same deployer with
    riskScore >= 70: -15 (cap -30); riskScore 45-69: -5 (cap -10)
  * Shared-holder cluster: each wallet holding >5% here AND >5% in
    another token: -5 (cap -15)
  * RugCheck risk score stored on the token node: -riskScore * 0.2 (cap -20)
  * Mint authority still active: -20 (supply can be inflated)
  * Freeze authority still active: -10 (holders can be frozen)

Verdicts: score >= 70 SAFE | 45-69 CAUTION | < 45 HIGH RISK.
A high score means the graph looks healthy — not a guarantee the token
is safe. Always do your own research.
"""

import argparse
import json
import os
import sys

# relate-db is installed with `pip install --user relate-db`; user site
# packages are not on sys.path by default on this system.
for _p in (
    os.path.expanduser("~/.local/lib/python3.12/site-packages"),
    os.path.expanduser("~/.local/lib/python3.11/site-packages"),
    os.path.expanduser("~/.local/lib/python3.13/site-packages"),
):
    if os.path.isdir(_p) and _p not in sys.path:
        sys.path.insert(0, _p)

import relate  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_DB = os.path.join(HERE, "data", "graph.rl")

Q_TOKEN = """
MATCH (t:Token {mint: $mint})
RETURN t.mint AS mint, t.symbol AS symbol, t.name AS name,
       t.riskScore AS riskScore, t.supply AS supply,
       t.mintAuthority AS mintAuthority, t.freezeAuthority AS freezeAuthority
"""

Q_DEPLOYER = """
MATCH (t:Token {mint: $mint})-[:DEPLOYED_BY]->(d:Wallet)-[:DEPLOYED_BY]-(other:Token)
WHERE other.mint <> $mint
RETURN d.address AS deployer, other.symbol AS otherToken,
       other.riskScore AS otherRiskScore
"""

Q_TOP10 = """
MATCH (t:Token {mint: $mint})<-[h:HOLDS]-(w:Wallet)
WITH h ORDER BY h.pct DESC LIMIT 10
RETURN sum(h.pct) AS top10pct, count(*) AS top10count
"""

Q_CLUSTER = """
MATCH (t:Token {mint: $mint})<-[h:HOLDS]-(w:Wallet)-[h2:HOLDS]->(t2:Token)
WHERE h.pct > 5 AND h2.pct > 5 AND t2.mint <> $mint
RETURN w.address AS wallet, t2.symbol AS otherToken,
       h.pct AS pctHere, h2.pct AS pctThere
"""

Q_LP = """
MATCH (t:Token {mint: $mint})<-[:POOL_FOR]-(p:Pool)
RETURN p.address AS pool, p.dex AS dex, p.lpLockedPct AS lpLockedPct
"""

Q_SYMBOL = """
MATCH (t:Token {symbol: $symbol})
RETURN t.mint AS mint, t.symbol AS symbol, t.name AS name LIMIT 1
"""


def _rows(db, query, params):
    return [dict(r) for r in db.execute(query, params)]


def _num(value, default=0.0):
    try:
        return float(value)
    except (TypeError, ValueError):
        return default


def score_token(db, mint):
    """Run the four signature queries and score the token. Returns a report dict."""
    token_rows = _rows(db, Q_TOKEN, {"mint": mint})
    if not token_rows:
        return None
    token = token_rows[0]

    evidence = {"deployer_tokens": [], "cluster_wallets": [], "pools": []}
    deductions = []

    # Q1 — deployer history
    for row in _rows(db, Q_DEPLOYER, {"mint": mint}):
        risk = _num(row.get("otherRiskScore"))
        evidence["deployer_tokens"].append(
            {"deployer": row["deployer"], "token": row["otherToken"], "riskScore": risk}
        )
    high = sum(1 for d in evidence["deployer_tokens"] if d["riskScore"] >= 70)
    mid = sum(1 for d in evidence["deployer_tokens"] if 45 <= d["riskScore"] < 70)
    if high:
        deductions.append(("Deployer launched %d high-risk token(s)" % high, -min(30, 15 * high)))
    if mid:
        deductions.append(("Deployer launched %d medium-risk token(s)" % mid, -min(10, 5 * mid)))

    # Q2 — top-10 holder concentration
    top10 = _rows(db, Q_TOP10, {"mint": mint})
    top10pct = _num(top10[0]["top10pct"]) if top10 and top10[0]["top10pct"] is not None else None
    evidence["top10pct"] = top10pct
    evidence["top10count"] = int(top10[0]["top10count"]) if top10 else 0
    if top10pct is None:
        deductions.append(("No holder data in graph", -10))
    elif top10pct > 70:
        deductions.append(("Top 10 holders control %.1f%% of supply" % top10pct, -30))
    elif top10pct > 50:
        deductions.append(("Top 10 holders control %.1f%% of supply" % top10pct, -20))
    elif top10pct > 30:
        deductions.append(("Top 10 holders control %.1f%% of supply" % top10pct, -10))

    # Q3 — shared-holder cluster
    for row in _rows(db, Q_CLUSTER, {"mint": mint}):
        evidence["cluster_wallets"].append(
            {
                "wallet": row["wallet"],
                "otherToken": row["otherToken"],
                "pctHere": _num(row["pctHere"]),
                "pctThere": _num(row["pctThere"]),
            }
        )
    n_cluster = len({c["wallet"] for c in evidence["cluster_wallets"]})
    if n_cluster:
        deductions.append(
            ("%d wallet(s) hold >5%% here and in another token" % n_cluster, -min(15, 5 * n_cluster))
        )

    # Q4 — liquidity lock
    pools = _rows(db, Q_LP, {"mint": mint})
    evidence["pools"] = [
        {"pool": p["pool"], "dex": p["dex"], "lpLockedPct": _num(p["lpLockedPct"])}
        for p in pools
    ]
    if not pools:
        deductions.append(("No liquidity pool data in graph", -10))
        evidence["lpLockedPct"] = None
    else:
        locked = max(p["lpLockedPct"] for p in evidence["pools"])
        evidence["lpLockedPct"] = locked
        if locked >= 90:
            pass
        elif locked >= 50:
            deductions.append(("Only %.1f%% of LP locked" % locked, -10))
        elif locked > 0:
            deductions.append(("Only %.1f%% of LP locked" % locked, -20))
        else:
            deductions.append(("Liquidity NOT locked", -25))

    # RugCheck risk score stored on the token node (0-100, higher = riskier)
    risk = _num(token.get("riskScore"))
    evidence["riskScore"] = risk
    if risk > 0:
        # round: 76 * 0.2 is 15.200000000000001 in float — never show that.
        deductions.append(("RugCheck risk score %.0f/100" % risk, -round(min(20, risk * 0.2), 1)))

    # Mint / freeze authority still active (addresses from the RugCheck report)
    evidence["mintAuthority"] = token.get("mintAuthority")
    evidence["freezeAuthority"] = token.get("freezeAuthority")
    if token.get("mintAuthority"):
        deductions.append(("Mint authority still active — supply can be inflated", -20))
    if token.get("freezeAuthority"):
        deductions.append(("Freeze authority still active — holders can be frozen", -10))

    score = max(0, min(100, round(100 + sum(d for _, d in deductions))))
    verdict = "SAFE" if score >= 70 else ("CAUTION" if score >= 45 else "HIGH RISK")

    return {
        "mint": token["mint"],
        "symbol": token.get("symbol"),
        "name": token.get("name"),
        "supply": token.get("supply"),
        "score": score,
        "verdict": verdict,
        "deductions": [{"reason": r, "points": d} for r, d in deductions],
        "evidence": evidence,
    }


def print_report(report):
    print("TokenGraph verdict — %(symbol)s (%(name)s)" % report)
    print("Mint: %s" % report["mint"])
    print("Score: %d/100  →  %s" % (report["score"], report["verdict"]))
    print()
    print("Why this score (graph evidence):")
    if not report["deductions"]:
        print("  (no deductions — clean graph)")
    for d in report["deductions"]:
        pts = d["points"]
        print("  %s%s  %s" % ("-" if pts < 0 else "+", "%g" % abs(pts), d["reason"]))
    ev = report["evidence"]
    print()
    print("Evidence paths:")
    print("  Top-10 holders: %s%% of supply"
          % ("%.1f" % ev["top10pct"] if ev["top10pct"] is not None else "unknown"))
    print("  LP locked: %s%%"
          % ("%.1f" % ev["lpLockedPct"] if ev["lpLockedPct"] is not None else "unknown"))
    print("  Mint authority: %s"
          % ("ACTIVE (%s…)" % ev["mintAuthority"][:8] if ev.get("mintAuthority") else "revoked"))
    print("  Freeze authority: %s"
          % ("ACTIVE (%s…)" % ev["freezeAuthority"][:8] if ev.get("freezeAuthority") else "revoked"))
    if ev["deployer_tokens"]:
        print("  Same deployer also launched:")
        for d in ev["deployer_tokens"]:
            print("    - %s (risk %.0f/100)" % (d["token"], d["riskScore"]))
    else:
        print("  Same deployer also launched: (none in graph)")
    if ev["cluster_wallets"]:
        print("  Shared big holders:")
        for c in ev["cluster_wallets"]:
            print("    - %s… holds %.1f%% here and %.1f%% in %s"
                  % (c["wallet"][:8], c["pctHere"], c["pctThere"], c["otherToken"]))
    else:
        print("  Shared big holders: (none in graph)")


def main(argv=None):
    parser = argparse.ArgumentParser(description="Vet a Solana token from the TokenGraph Relate store.")
    parser.add_argument("mint", nargs="?", help="Token mint address")
    parser.add_argument("--symbol", help="Look up the token by symbol instead of mint")
    parser.add_argument("--db", default=DEFAULT_DB, help="Path to the .rl graph store")
    parser.add_argument("--json", action="store_true", help="Print the report as JSON")
    args = parser.parse_args(argv)

    if not os.path.exists(args.db):
        print("Graph store not found: %s" % args.db, file=sys.stderr)
        print("Build it first: relate -d %s < data/seed.cypher" % args.db, file=sys.stderr)
        return 1

    db = relate.connect(args.db)

    mint = args.mint
    if args.symbol and not mint:
        rows = _rows(db, Q_SYMBOL, {"symbol": args.symbol})
        if not rows:
            print("No token with symbol %s in the graph." % args.symbol, file=sys.stderr)
            return 2
        mint = rows[0]["mint"]

    if not mint:
        parser.print_usage(sys.stderr)
        print("Give a mint address or --symbol.", file=sys.stderr)
        return 2

    report = score_token(db, mint)
    if report is None:
        print("Token %s is not in the graph." % mint, file=sys.stderr)
        print("Try a token from the snapshot, or fetch it with collector.py (live mode).", file=sys.stderr)
        return 2

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print_report(report)
    return 0


if __name__ == "__main__":
    sys.exit(main())
