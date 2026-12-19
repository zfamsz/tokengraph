# TokenGraph — judge paths

TokenGraph vets Solana tokens from their relationship graph. The fastest path needs no install: open the [GitHub Pages demo](https://zfamsz.github.io/tokengraph/) or open `index.html` from a clone.

## 1 minute — see the verdict

1. Open the demo.
2. Select **RENDER** on the verdict board.
3. Read the 35/100 HIGH RISK result, its deductions, relationship graph, and query log.
4. Compare it with **POPCAT** at 90/100 SAFE.

That is the whole idea: same graph questions, visibly different relationships.

## 5 minutes — run the evidence

From the repository root:

```bash
python3 -m unittest discover -s tests -v
```

These offline tests check the six committed scores, verdict thresholds, deduction arithmetic, board/report agreement, graph presence, copyable commands, lazy gallery frames, and reduced-motion/mobile CSS. They do not use the network or open `data/graph.rl`.

Then read:

- `queries.cypher` — the four signature graph questions.
- `data/PROVENANCE.md` — where the snapshot numbers came from and what is missing.
- The **Honest limits** section on the landing page.

## 15 minutes — run the live graph path

Install the Relate Python package using the route in `README.md`, then:

```bash
python3 vet.py --symbol RENDER
python3 serve.py --port 8000
```

Open `http://127.0.0.1:8000/`. The server reads the committed `data/graph.rl` store through the same scoring code as the CLI. Stop other TokenGraph processes first because the store is single-process.

For the deeper audit, inspect `vet.py` for deduction rules, `serve.py` for the single-connection server design, and `collector.py`/`build_snapshot.py` for how a fresh snapshot is collected and regenerated.

## What to notice

- Six real tokens, 52 wallets, 18 pools, and no invented deployer edges.
- BOME and RENDER share two wallets above the 5% threshold.
- ORCA is penalised for an active mint authority without being labelled HIGH RISK.
- A SAFE score means the snapshot relationships look healthy, not that a token is guaranteed safe.
