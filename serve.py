#!/usr/bin/env python3
"""TokenGraph demo server (Python standard library only).

Serves the static demo UI and a small JSON API backed by the Relate
graph store (data/graph.rl) via relate-db — no external services.

    python3 serve.py [--port 8000] [--db data/graph.rl]

Routes:
    GET  /                  -> index.html
    GET  /app.js, /styles.css, /data/tokens.json -> static files
    GET  /api/tokens        -> snapshot tokens with verdicts
    POST /api/vet           -> {"mint": ...} or {"symbol": ...} -> verdict report
    GET  /api/graph?mint=.. -> subgraph (nodes + edges) for the SVG visualizer
"""

import argparse
import json
import os
import sys
from http.server import HTTPServer, SimpleHTTPRequestHandler
from urllib.parse import urlparse, parse_qs

HERE = os.path.dirname(os.path.abspath(__file__))

import vet  # noqa: E402  (vet.py handles the relate-db import path)

Q_GRAPH_NODES = """
MATCH (t:Token {mint: $mint})
OPTIONAL MATCH (t)-[:DEPLOYED_BY]->(d:Wallet)
OPTIONAL MATCH (t)<-[:POOL_FOR]-(p:Pool)
OPTIONAL MATCH (t)<-[h:HOLDS]-(w:Wallet)
WITH t, d, p, w, h ORDER BY h.pct DESC
RETURN t, d, p, w, h
"""


def subgraph(db, mint):
    """Build a node/edge list around one token for the visualizer."""
    nodes = {}
    edges = []

    def add_node(node_id, label, kind, extra=None):
        if node_id not in nodes:
            nodes[node_id] = {"id": node_id, "label": label, "type": kind}
            if extra:
                nodes[node_id].update(extra)

    token_rows = vet._rows(db, vet.Q_TOKEN, {"mint": mint})
    if not token_rows:
        return None
    token = token_rows[0]
    add_node(mint, token.get("symbol") or mint[:8], "token",
             {"riskScore": vet._num(token.get("riskScore"))})

    for row in vet._rows(db, vet.Q_DEPLOYER, {"mint": mint}):
        add_node(row["deployer"], row["deployer"][:8], "wallet", {"kind": "deployer"})
        edges.append({"from": mint, "to": row["deployer"], "label": "DEPLOYED_BY"})
        other_mint_rows = vet._rows(
            db, "MATCH (t:Token {symbol: $symbol}) RETURN t.mint AS mint", {"symbol": row["otherToken"]}
        )
        if other_mint_rows:
            other_mint = other_mint_rows[0]["mint"]
            add_node(other_mint, row["otherToken"], "token",
                     {"riskScore": row["otherRiskScore"]})
            edges.append({"from": row["deployer"], "to": other_mint, "label": "DEPLOYED_BY"})

    for row in vet._rows(db, vet.Q_LP, {"mint": mint}):
        add_node(row["pool"], (row["dex"] or "Pool"), "pool",
                 {"lpLockedPct": vet._num(row["lpLockedPct"])})
        edges.append({"from": row["pool"], "to": mint, "label": "POOL_FOR"})

    holders = vet._rows(
        db,
        # The visualizer shows the top 6 holders; the verdict (Q2) still
        # uses the full top 10 from the store.
        "MATCH (t:Token {mint: $mint})<-[h:HOLDS]-(w:Wallet) "
        "RETURN w.address AS wallet, h.pct AS pct ORDER BY h.pct DESC LIMIT 6",
        {"mint": mint},
    )
    for row in holders:
        add_node(row["wallet"], row["wallet"][:8], "wallet",
                 {"kind": "holder", "pct": vet._num(row["pct"])})
        edges.append({"from": row["wallet"], "to": mint,
                      "label": "HOLDS %.1f%%" % vet._num(row["pct"])})

    # De-duplicate edges (the deployer query can repeat pairs).
    seen = set()
    unique_edges = []
    for e in edges:
        key = (e["from"], e["to"], e["label"])
        if key not in seen:
            seen.add(key)
            unique_edges.append(e)

    return {"nodes": list(nodes.values()), "edges": unique_edges}


class Handler(SimpleHTTPRequestHandler):
    db_path = os.path.join(HERE, "data", "graph.rl")
    # ONE shared connection, opened once in main(). Two Relate facts force
    # this shape: (1) connections are thread-affine (DB-API threadsafety
    # = 1) — a connection must be used on the thread that opened it, so
    # the server is single-threaded (HTTPServer, not ThreadingHTTPServer);
    # (2) the store takes an exclusive lock — a second connection while
    # the first is alive fails with "storage locked". A single connection
    # also means the store can only be opened by one process: do not run
    # build_snapshot.py or vet.py against the same store file while this
    # server is running.
    db = None

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=HERE, **kwargs)

    def log_message(self, fmt, *args):  # keep stdout clean
        sys.stderr.write("[tokengraph] %s\n" % (fmt % args))

    def _send_json(self, payload, status=200):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _get_db(self):
        return Handler.db

    def do_GET(self):
        parsed = urlparse(self.path)
        if parsed.path == "/api/tokens":
            db = self._get_db()
            rows = vet._rows(
                db, "MATCH (t:Token) RETURN t.mint AS mint, t.symbol AS symbol, "
                    "t.name AS name, t.riskScore AS riskScore ORDER BY t.symbol",
                {},
            )
            out = []
            for row in rows:
                report = vet.score_token(db, row["mint"])
                out.append({
                    "mint": row["mint"], "symbol": row["symbol"], "name": row["name"],
                    "riskScore": vet._num(row["riskScore"]),
                    "score": report["score"], "verdict": report["verdict"],
                })
            self._send_json({"tokens": out})
            return
        if parsed.path == "/api/graph":
            mint = parse_qs(parsed.query).get("mint", [None])[0]
            if not mint:
                self._send_json({"error": "mint query param required"}, status=400)
                return
            graph = subgraph(self._get_db(), mint)
            if graph is None:
                self._send_json({"error": "token not in graph"}, status=404)
                return
            self._send_json(graph)
            return
        if parsed.path == "/":
            self.path = "/index.html"
        super().do_GET()

    def do_POST(self):
        parsed = urlparse(self.path)
        if parsed.path != "/api/vet":
            self._send_json({"error": "unknown route"}, status=404)
            return
        try:
            length = int(self.headers.get("Content-Length") or 0)
            payload = json.loads(self.rfile.read(length) or b"{}")
        except (ValueError, OSError):
            self._send_json({"error": "invalid JSON body"}, status=400)
            return
        mint = payload.get("mint")
        symbol = payload.get("symbol")
        db = self._get_db()
        if symbol and not mint:
            rows = vet._rows(db, vet.Q_SYMBOL, {"symbol": symbol})
            if not rows:
                self._send_json({"error": "no token with symbol %s" % symbol}, status=404)
                return
            mint = rows[0]["mint"]
        if not mint:
            self._send_json({"error": "mint or symbol required"}, status=400)
            return
        report = vet.score_token(db, mint)
        if report is None:
            self._send_json({"error": "token not in graph"}, status=404)
            return
        self._send_json(report)


def main(argv=None):
    parser = argparse.ArgumentParser(description="TokenGraph demo server.")
    parser.add_argument("--port", type=int, default=8000)
    parser.add_argument("--db", default=os.path.join(HERE, "data", "graph.rl"))
    args = parser.parse_args(argv)
    Handler.db_path = args.db
    Handler.db = vet.relate.connect(args.db)
    # Single-threaded on purpose: the Relate connection is thread-affine,
    # so it must be opened and used on this same (main) thread.
    server = HTTPServer(("0.0.0.0", args.port), Handler)
    print("TokenGraph demo at http://127.0.0.1:%d/ (graph: %s)" % (args.port, args.db))
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopping.")
    finally:
        Handler.db.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
