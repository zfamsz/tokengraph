"""Offline smoke tests for TokenGraph's committed snapshot and landing page.

These tests deliberately do not import vet.py (which needs relate-db), open
data/graph.rl, or touch the network. They verify that the static demo data is
internally consistent and that the published scores still follow the visible
deduction arithmetic.
"""

import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

EXPECTED = {
    "POPCAT": (90, "SAFE"),
    "PYTH": (89, "SAFE"),
    "BOME": (62, "CAUTION"),
    "RAY": (59, "CAUTION"),
    "ORCA": (46, "CAUTION"),
    "RENDER": (35, "HIGH RISK"),
}


def load_snapshot():
    text = (ROOT / "data" / "snapshot.js").read_text(encoding="utf-8")
    prefix = "window.TOKENGRAPH_SNAPSHOT = "
    start = text.index(prefix) + len(prefix)
    payload = text[start:].strip()
    if payload.endswith(";"):
        payload = payload[:-1]
    return json.loads(payload)


class SnapshotSmokeTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.snapshot = load_snapshot()
        cls.tokens = {token["symbol"]: token for token in cls.snapshot["tokens"]}

    def test_expected_tokens_scores_and_verdicts(self):
        self.assertEqual(set(self.tokens), set(EXPECTED))
        for symbol, (score, verdict) in EXPECTED.items():
            with self.subTest(symbol=symbol):
                self.assertEqual(self.tokens[symbol]["score"], score)
                self.assertEqual(self.tokens[symbol]["verdict"], verdict)

    def test_reports_match_board_and_deduction_arithmetic(self):
        reports = self.snapshot["reports"]
        self.assertEqual(len(reports), len(EXPECTED))
        for token in self.snapshot["tokens"]:
            with self.subTest(symbol=token["symbol"]):
                report = reports[token["mint"]]
                self.assertEqual(report["symbol"], token["symbol"])
                self.assertEqual(report["score"], token["score"])
                self.assertEqual(report["verdict"], token["verdict"])
                deducted = sum(item["points"] for item in report["deductions"])
                recalculated = max(0, min(100, round(100 + deducted)))
                self.assertEqual(recalculated, report["score"])

    def test_verdict_thresholds(self):
        for token in self.snapshot["tokens"]:
            score = token["score"]
            expected = "SAFE" if score >= 70 else "CAUTION" if score >= 45 else "HIGH RISK"
            self.assertEqual(token["verdict"], expected)

    def test_graphs_exist_for_every_token(self):
        graphs = self.snapshot["graphs"]
        for token in self.snapshot["tokens"]:
            with self.subTest(symbol=token["symbol"]):
                graph = graphs[token["mint"]]
                self.assertTrue(graph["nodes"])
                self.assertIn(token["mint"], {node["id"] for node in graph["nodes"]})


class LandingSmokeTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.html = (ROOT / "index.html").read_text(encoding="utf-8")
        cls.css = (ROOT / "styles.css").read_text(encoding="utf-8")
        cls.js = (ROOT / "app.js").read_text(encoding="utf-8")

    def test_demo_hooks_still_exist(self):
        for element_id in (
            "mint-input",
            "vet-btn",
            "verdict",
            "graph-wrap",
            "graph",
            "agent-log-wrap",
            "agent-log",
            "token-list",
            "copy-status",
        ):
            self.assertIn(f'id="{element_id}"', self.html)

    def test_real_commands_have_copy_buttons(self):
        commands = re.findall(r'data-copy="([^"]+)"', self.html)
        self.assertIn("python3 -m unittest discover -s tests -v", commands)
        self.assertIn("python3 vet.py --symbol RENDER", commands)
        self.assertIn("python3 serve.py --port 8000", commands)
        self.assertIn("navigator.clipboard.writeText", self.js)

    def test_gallery_frames_are_lazy_and_captioned(self):
        for frame in ("v2-frame-03.jpg", "v2-frame-04.jpg"):
            self.assertIn(f'src="demo/{frame}"', self.html)
            self.assertTrue((ROOT / "demo" / frame).is_file())
        self.assertGreaterEqual(self.html.count('loading="lazy"'), 2)
        self.assertGreaterEqual(self.html.count("<figcaption"), 3)

    def test_live_mint_path_exists(self):
        self.assertIn("api.rugcheck.xyz", self.js)
        self.assertIn("vetLive", self.js)
        self.assertIn("live: true", self.js)
        self.assertIn("Live API unreachable", self.js)
        self.assertIn("Paste any Solana mint", self.html)

    def test_reduced_motion_and_mobile_rules_exist(self):
        self.assertIn("@media (prefers-reduced-motion: reduce)", self.css)
        self.assertIn("@media (max-width: 560px)", self.css)
        self.assertIn(".pulses { display: none; }", self.css)


if __name__ == "__main__":
    unittest.main()
