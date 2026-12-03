# TokenGraph

An agent that vets new Solana tokens from their **relationship graph** — not just market numbers.

Paste a mint address. TokenGraph runs four Cypher queries against a [Relate](https://relatedb.ai) graph store (tokens, wallets, liquidity pools) and scores the token 0–100: **≥70 SAFE, 45–69 CAUTION, <45 HIGH RISK**. Every deduction is shown with the graph evidence behind it.

Built for the [Relate by Neo4j Hackathon](https://relate.devpost.com/) (submit by 12 Dec 2026). Author: **zfamsz**. License: MIT.

## Demo

**Static demo (no server needed):** open `index.html` — or the GitHub Pages link once deployed. The page ships with an embedded snapshot (`data/snapshot.js`, generated from the graph store), so the board, verdicts, agent log, and relationship graph all work from a plain file open.

**Local server (live vetting of the committed graph):**

```bash
# 1. Install Relate (Linux x86_64; see INSTALL below for verification)
curl -fsSL https://relatedb.ai/install.sh | sh
pip install --user relate-db

# 2. The store is committed — data/graph.rl is ready to query.
#    To rebuild it from the seed:
relate -d data/graph.rl < data/seed.cypher

# 3. Serve the demo
python3 serve.py --port 8000
# open http://127.0.0.1:8000/
```

Vet from the command line:

```bash
python3 vet.py --symbol RENDER
python3 vet.py rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof --json
```

Ask the graph directly (any agent can do this via MCP — see below):

```bash
relate -d data/graph.rl 'MATCH (t:Token) RETURN t.symbol, t.riskScore ORDER BY t.symbol'
```

## How the score is made

Start at 100, deduct. All evidence comes from Cypher queries in `queries.cypher` — see that file for the exact queries.

| Rule | Deduction |
|---|---|
| Liquidity lock ≥90% / 50–89% / 1–49% / 0% / no pool data | 0 / −10 / −20 / −25 / −10 |
| Top-10 holders ≤30% / 31–50% / 51–70% / >70% of supply | 0 / −10 / −20 / −30 |
| Deployer launched another token, risk ≥70 (cap −30) / 45–69 (cap −10) | −15 / −5 each |
| Each wallet holding >5% here AND >5% in another token (cap −15) | −5 each |
| RugCheck risk score stored on the token node | −score × 0.2 (cap −20) |
| Mint authority still active (supply can be inflated) | −20 |
| Freeze authority still active (holders can be frozen) | −10 |

The LP rule uses the best-locked pool in the graph; the top-10 rule uses the top 10 holder wallets by share.

## Snapshot data (3 Dec 2026)

Six real Solana tokens, fetched from the RugCheck API + Solana public RPC. No dummy data. Full provenance (sources, per-token notes, anomalies) is in `data/PROVENANCE.md`; raw RugCheck reports are kept in `data/raw/` (not committed — see `.gitignore`).

| Token | Score | Verdict | Main drivers |
|---|---|---|---|
| POPCAT | 90 | SAFE | Clean RugCheck (1/100), authorities revoked |
| PYTH | 89 | SAFE | RugCheck 7/100, authorities revoked |
| BOME | 62 | CAUTION | Top-10 68.6%, 2 shared big holders with RENDER |
| RAY | 59 | CAUTION | Top-10 77.8% |
| ORCA | 46 | CAUTION | Mint authority still active (−20) |
| RENDER | 35 | HIGH RISK | Mint + freeze authority active, RugCheck 76/100 |

The store holds 6 tokens, 52 wallets, 18 pools, 55 HOLDS, 18 POOL_FOR, 5 PROVIDES_LIQUIDITY, and 2 SHARES_HOLDER_WITH edges.

**Honesty notes — read before trusting any score:**

- **No deployer data in this snapshot.** RugCheck returns `creator: null` for all six tokens, so the graph has no `DEPLOYED_BY` edges. The deployer query exists and runs — it just finds nothing here. Inventing a deployer would be fabrication; the gap is documented, not hidden. Live-collected new tokens may carry a creator.
- **ORCA scores 46, not HIGH RISK, on purpose.** Its mint authority is active by design (a DEX governance token with ongoing emissions) — the graph still deducts the full −20 for it, but its holder spread is moderate. A generic risk score would call it high-risk; the graph says: flagged, but not damning. Judge the reasoning, not just the number.
- **LP lock uses the best-locked pool.** A token can have one fully locked pool and one unlocked pool; the score takes the best. The full pool list is in the graph if you want the stricter view.
- **A high score is not a safety guarantee.** It means the relationships look healthy. New tokens can have thin graphs. Always do your own research.

## Refresh the snapshot (live mode)

```bash
# Collect fresh real data for any mints (RugCheck + Solana RPC, no key)
python3 collector.py --mints <MINT> [<MINT> ...]
# Rebuild the store and the static snapshot (stop serve.py first —
# the store can only be opened by one process at a time)
relate -d data/graph.rl < data/seed.cypher
python3 build_snapshot.py
```

`collector.py` is standard library only. It skips tokens RugCheck cannot report on (never fakes them), records the RPC confirmation of each supply, and appends a dated run block to `data/PROVENANCE.md`. Set `SOLANA_RPC_URL` to use your own RPC endpoint first. `getTokenLargestAccounts` fails on every public RPC tried, so top holders come from RugCheck only — documented in `data/PROVENANCE.md`.

## MCP — let an agent query the graph

`.mcp.json` exposes the store read-only over MCP (stdio):

```bash
relate serve --mcp stdio --database data/graph.rl --read-only
# or: claude mcp add tokengraph -- relate serve --mcp stdio --database data/graph.rl --read-only
```

An agent connected this way can run the four signature queries itself. The store is single-process: stop `serve.py` (and any `vet.py`/`build_snapshot.py` run) before opening it over MCP, and vice versa.

## Files

| File | What it is |
|---|---|
| `index.html` / `styles.css` / `app.js` | Static demo UI (no build step, no CDN, no external requests) |
| `data/graph.rl` | Committed Relate store (single file, Parquet-backed) |
| `data/seed.cypher` | Cypher that builds the store |
| `data/tokens.json` | Snapshot source data (RugCheck + RPC) |
| `data/snapshot.js` | Embedded snapshot for the static demo (generated by `build_snapshot.py`) |
| `data/PROVENANCE.md` | Where every number came from, and what is missing |
| `vet.py` | Scoring engine (the four queries + rules above) |
| `queries.cypher` | The four signature queries, documented |
| `serve.py` | Demo server (stdlib only; single-threaded by design — see below) |
| `collector.py` | Snapshot collector (RugCheck + Solana RPC, stdlib only) |
| `build_snapshot.py` | Regenerates `data/snapshot.js` from the store |
| `.mcp.json` | Read-only MCP server config |

## Two Relate facts that shaped the server

`serve.py` is single-threaded with one shared connection, on purpose:

1. **Connections are thread-affine** (DB-API threadsafety = 1). A connection used from a thread other than the one that opened it raises `ProgrammingError`. A threaded server with per-request connections cannot share one, and per-request connections hit fact 2.
2. **The store takes an exclusive lock.** Opening a second connection while the first is alive fails with `OperationalError: storage locked`. Rapid sequential requests with per-request connections raced the close and failed intermittently.

One connection, one thread, no race. For a demo server that is the right trade-off; each request takes ~100 ms.

## Install verification

The release binary was verified before use: SHA256 checksum against the release `SHA256SUMS`, plus the SSH release signature (`ssh-keygen -Y verify` with the pinned `relate-release` key). Telemetry is off (`relate telemetry off`). Install artifacts live in `../install/`.

## AI use disclosure

This project was built with AI assistance (code, scoring design, and documentation were drafted with an AI coding agent and reviewed by the author). All data was fetched from live public sources (RugCheck API, Solana public RPC) and verified by hand; no holder, supply, or authority value was invented. The author reviewed and tested every part before submission.

## License

MIT. Author: zfamsz.
