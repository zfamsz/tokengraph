# TokenGraph

**Market numbers can look fine. Relationships tell on a token.**

TokenGraph vets Solana tokens from their relationship graph: deployer history, top-holder concentration, shared-holder clusters, and liquidity locks. Four Cypher queries run against a [Relate](https://relatedb.ai) graph store, and every deduction behind the 0–100 score is shown.

- **≥70 SAFE**
- **45–69 CAUTION**
- **<45 HIGH RISK**

Built for the [Relate by Neo4j Hackathon](https://relate.devpost.com/). Author: **zfamsz**. License: MIT.

## Try it first

**Fastest demo:** [zfamsz.github.io/tokengraph](https://zfamsz.github.io/tokengraph/)

Paste any Solana mint on that page to vet it **live**: the browser fetches the public RugCheck report (no account or API key) and scores it with the same deduction rules as `vet.py`. Deployer and shared-holder history need the graph store, so live reports say so instead of inventing it. The six-token board is the committed snapshot fallback when the live API is unreachable.

Select **RENDER** for a 35/100 HIGH RISK report, then compare **POPCAT** at 90/100 SAFE.

## Judge paths

See [`JUDGES.md`](JUDGES.md) for the short version.

| Time | Path |
|---|---|
| **1 minute** | Open the demo, select RENDER, then POPCAT. Read the deductions and graph. |
| **5 minutes** | Run the offline tests below; read `queries.cypher` and `data/PROVENANCE.md`. |
| **15 minutes** | Install Relate, run `vet.py`, serve the live local demo, and inspect the scoring/server code. |

## Run the checks

These commands are real and offline. They do not open or change `data/graph.rl`:

```bash
python3 -m unittest discover -s tests -v
python3 -m py_compile vet.py serve.py collector.py build_snapshot.py tests/test_snapshot.py
node --check app.js
node --check data/snapshot.js
```

The smoke tests lock the six snapshot scores and verdicts, recalculate each score from its deductions, check board/report/graph agreement, and verify the landing page hooks, copyable commands, lazy demo gallery, mobile rules, and reduced-motion handling.

## Run the live graph path

Install Relate and its Python package first. The original build verified the release checksum and signature before use; follow the current Relate installation instructions for your platform, then install the Python package:

```bash
pip install --user relate-db
```

Vet a token from the committed store:

```bash
python3 vet.py --symbol RENDER
python3 vet.py rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof --json
```

Serve the demo against the same store:

```bash
python3 serve.py --port 8000
# open http://127.0.0.1:8000/
```

Ask the graph directly:

```bash
relate -d data/graph.rl 'MATCH (t:Token) RETURN t.symbol, t.riskScore ORDER BY t.symbol'
```

The store is single-process. Stop `serve.py` before running `vet.py`, `build_snapshot.py`, or an MCP session against the same file, and vice versa.

## How the score is made

Start at 100 and deduct. Evidence comes from the queries in [`queries.cypher`](queries.cypher); rules live in [`vet.py`](vet.py).

| Rule | Deduction |
|---|---|
| Liquidity lock ≥90% / 50–89% / 1–49% / 0% / no pool data | 0 / −10 / −20 / −25 / −10 |
| Top-10 holders ≤30% / 31–50% / 51–70% / >70% of supply | 0 / −10 / −20 / −30 |
| Deployer launched another token, risk ≥70 (cap −30) / 45–69 (cap −10) | −15 / −5 each |
| Each wallet holding >5% here and >5% in another token (cap −15) | −5 each |
| RugCheck risk score stored on the token node | −score × 0.2 (cap −20) |
| Mint authority still active | −20 |
| Freeze authority still active | −10 |

The LP rule uses the best-locked pool in the graph. The holder rule uses the ten largest holder wallets by share.

## Snapshot evidence

Six real Solana tokens fetched on 3 December 2026 from the RugCheck API and Solana public RPC. Full provenance, anomalies, and missing fields are documented in [`data/PROVENANCE.md`](data/PROVENANCE.md).

| Token | Score | Verdict | Main drivers |
|---|---:|---|---|
| POPCAT | 90 | SAFE | Clean RugCheck score, authorities revoked |
| PYTH | 89 | SAFE | Low stored risk, authorities revoked |
| BOME | 62 | CAUTION | Top 10 hold 68.6%; two shared big holders with RENDER |
| RAY | 59 | CAUTION | Top 10 hold 77.8% |
| ORCA | 46 | CAUTION | Mint authority active, moderate holder spread |
| RENDER | 35 | HIGH RISK | Mint and freeze authorities active; stored risk 76/100 |

The store holds 6 tokens, 52 wallets, 18 pools, 55 HOLDS, 18 POOL_FOR, 5 PROVIDES_LIQUIDITY, and 2 SHARES_HOLDER_WITH edges.

## Honest limits

- **No deployer data in this snapshot.** RugCheck returned `creator: null` for all six tokens, so the graph has no `DEPLOYED_BY` edges. The deployer query exists and runs; it finds nothing here. Inventing a deployer would be fabrication.
- **ORCA scores 46 on purpose.** Its mint authority is active by design, and TokenGraph still applies the full −20. The moderate holder spread keeps it in CAUTION rather than HIGH RISK.
- **LP lock uses the best-locked pool.** A token can have both locked and unlocked pools; inspect the full pool list for the stricter view.
- **SAFE is not a safety guarantee.** It means the relationships in the snapshot look healthy. New or thin graphs deserve extra suspicion.

## Refresh the snapshot

Live collection is separate from the committed demo:

```bash
python3 collector.py --mints <MINT> [<MINT> ...]
relate -d data/graph.rl < data/seed.cypher
python3 build_snapshot.py
```

Stop `serve.py` first. `collector.py` uses only the Python standard library, skips tokens RugCheck cannot report on, records supply confirmation, and appends provenance notes. Set `SOLANA_RPC_URL` to prefer your own RPC endpoint.

## MCP

`.mcp.json` exposes the store read-only over MCP stdio:

```bash
relate serve --mcp stdio --database data/graph.rl --read-only
```

An MCP client can then run the graph queries itself. Respect the single-process store limit above.

## CI and dependency updates

GitHub Actions runs the offline Python compile checks, snapshot smoke tests, and JavaScript syntax checks on pushes and pull requests. It does not need network access to token data and does not modify the graph store.

Dependabot watches the GitHub Actions versions weekly. There is no pip manifest to watch: the project code is standard-library Python plus the externally installed `relate-db` package.

## Files

| File | Purpose |
|---|---|
| `index.html` / `styles.css` / `app.js` | Landing page and interactive snapshot demo; no build step or external assets |
| `JUDGES.md` | 1/5/15-minute evaluation paths |
| `tests/test_snapshot.py` | Offline snapshot, scoring-arithmetic, and landing smoke tests |
| `.github/workflows/ci.yml` | Offline CI checks |
| `.github/dependabot.yml` | Weekly GitHub Actions update checks |
| `data/graph.rl` | Committed Relate graph store |
| `data/seed.cypher` | Cypher that builds the store |
| `data/tokens.json` | Snapshot source data |
| `data/snapshot.js` | Generated static-demo snapshot |
| `data/PROVENANCE.md` | Sources, anomalies, and missing data |
| `vet.py` | Four-query scoring engine and CLI |
| `queries.cypher` | Documented signature queries |
| `serve.py` | Single-threaded local demo server and JSON API |
| `collector.py` | Live RugCheck/RPC snapshot collector |
| `build_snapshot.py` | Regenerates `data/snapshot.js` from the store |
| `demo/` | Recorded demo frames and videos; the landing gallery lazy-loads selected frames only |
| `.mcp.json` | Read-only MCP server config |

## Why the server is single-threaded

`serve.py` keeps one shared Relate connection on one thread by design:

1. Relate connections are thread-affine.
2. The store takes an exclusive lock, so competing connections can fail.

For a local demo, one connection and roughly 100 ms requests are the right trade-off.

## License

MIT. Author: zfamsz.
