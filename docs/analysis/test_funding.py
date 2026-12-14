"""Reproduce the published application checks using archived model outputs."""

import json
import unittest
from pathlib import Path

from funding.eligibility import Condition, interpret
from funding.qa import source_quote

ROOT = Path(__file__).resolve().parents[2]


def rows(path):
    return [json.loads(line) for line in (ROOT / path).read_text().splitlines()]


class PublishedResults(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.predictions = rows("docs/analysis/benchmarks/funding-agent/predictions.jsonl")
        cls.records = {
            r["id"]: r for r in rows("funding-agent/benchmark/data/corpus.jsonl")
        }

    def cases(self, task):
        return [r for r in self.predictions if r["task"] == task]

    def test_decisions_from_archived_probabilities(self):
        cases = self.cases("eligibility")
        self.assertEqual(len(cases), 48)
        for case in cases:
            with self.subTest(case=case["id"]):
                rule = Condition(case["id"], case["record_id"], {"span": case["condition"]})
                decision = interpret(rule, case["probabilities"], 0.70)
                self.assertEqual(decision["status"], case["predicted"])

    def test_ranking_preserves_all_candidates(self):
        cases = self.cases("matching")
        self.assertEqual(len(cases), 16)
        for case in cases:
            with self.subTest(case=case["id"]):
                self.assertCountEqual(case["semantic_ranking"], self.records.keys())
                self.assertCountEqual(case["ranking"], self.records.keys())
                ranked = sorted(case["results"], key=lambda r: (-r["score"], r["id"]))
                self.assertEqual(case["ranking"], [r["id"] for r in ranked])

    def test_quotes_belong_to_selected_summary(self):
        cases = self.cases("qa")
        self.assertEqual(len(cases), 24)
        for case in cases:
            with self.subTest(case=case["id"]):
                record = self.records[case["record_id"]]
                self.assertFalse(case["complete"] and not case["claims"])
                for claim in case["claims"]:
                    self.assertEqual(claim["url"], record["detail_page_url"] or record["source_url"])
                    self.assertEqual(source_quote(record["summary"], claim["quote"]), claim["quote"])


if __name__ == "__main__":
    unittest.main()
