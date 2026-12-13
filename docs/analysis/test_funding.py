"""Pruebas de la memoria con respuestas de modelo y almacén controladas."""

import unittest
from unittest.mock import Mock

from funding.config import Config
from funding.eligibility import aggregate
from funding.matching import evaluate
from funding.qa import answer


def distribution(s, v, a, u):
    return {"satisfied": s, "not_satisfied": v, "not_applicable": a, "undetermined": u}


class Ranking(unittest.TestCase):
    def setUp(self):
        self.config = Config.load()
        self.client = Mock()

    def compare(self, *rows):
        records = []
        for i, (distance, values) in enumerate(rows):
            records.append(
                {
                    "id": i,
                    "distance": distance,
                    "metadata": {
                        self.config.eligibility_field: [{"span": k} for k in values]
                    },
                }
            )
        probabilities = {k: v for _, values in rows for k, v in values.items()}
        self.client.probabilities.side_effect = lambda state, *a, **kw: probabilities[
            state["target"]["span"]
        ]
        return evaluate(records, {}, self.client, self.config)

    def test_missing(self):
        self.assertEqual(aggregate([]), ("uncertain", 0.0))

    def test_inapplicable(self):
        self.assertEqual(
            aggregate(
                [
                    {
                        "status": "not_applicable",
                        "probabilities": distribution(0, 0, 1, 0),
                    }
                ]
            ),
            ("uncertain", 0.5),
        )

    def test_two_candidates(self):
        first, second = self.compare(
            (0.20, {"A": distribution(0.69, 0.1, 0.01, 0.20)}),
            (0.40, {"B": distribution(0.90, 0.05, 0.02, 0.03)}),
        )
        self.assertEqual([first["id"], second["id"]], [1, 0])
        self.assertEqual([first["status"], second["status"]], ["eligible", "uncertain"])
        self.assertAlmostEqual(first["score"], 0.83)
        self.assertAlmostEqual(second["score"], 0.80)

    def test_violation(self):
        (record,) = self.compare(
            (
                0,
                {
                    "A": distribution(0.9, 0.1, 0, 0),
                    "B": distribution(0.1, 0.70, 0, 0.2),
                },
            )
        )
        self.assertEqual(record["status"], "ineligible")

    def test_minimum(self):
        (record,) = self.compare(
            (
                0.4,
                {
                    "A": distribution(0.9, 0.05, 0.02, 0.03),
                    "B": distribution(0.70, 0.2, 0.02, 0.08),
                },
            )
        )
        self.assertEqual(record["status"], "eligible")
        self.assertAlmostEqual(record["score"], 0.78)


class Verification(unittest.TestCase):
    def setUp(self):
        self.store, self.emb, self.gen, self.client = (Mock() for _ in range(4))
        self.emb.embed.return_value = [[1.0, 0.0]]
        self.store.search_chunks.return_value = [
            {
                "citation_id": "d",
                "text": "Solo se admiten pymes.",
                "url": "https://example.org/bases.pdf#old",
                "page_start": 7,
                "heading": "Bases",
            }
        ]
        self.claim = {
            "claim": "Se admiten únicamente pymes.",
            "citation_id": "d",
            "quote": "Solo se admiten pymes.",
        }
        self.client.probabilities.return_value = {
            "supported": 0.70,
            "unsupported": 0.30,
        }

    def query(self, *claims):
        self.gen.generate.return_value = {"claims": list(claims), "complete": True}
        return answer(
            self.store,
            self.emb,
            self.gen,
            self.client,
            Config.load(),
            7,
            "¿Quién puede solicitarla?",
        )

    def test_link(self):
        (result,) = self.query(self.claim)
        self.assertEqual(result["url"], "https://example.org/bases.pdf#page=7")

    def test_unknown_id(self):
        self.assertEqual(self.query(dict(self.claim, citation_id="otro")), [])

    def test_wrong_quote(self):
        self.assertEqual(self.query(dict(self.claim, quote="Se admiten pymes.")), [])
        self.client.probabilities.assert_not_called()

    def test_partial(self):
        self.assertEqual(len(self.query(self.claim, dict(self.claim, claim="Otra afirmación", quote=""))), 1)

    def test_threshold(self):
        self.client.probabilities.return_value = {
            "supported": 0.69,
            "unsupported": 0.31,
        }
        self.assertEqual(self.query(self.claim), [])

    def test_schema(self):
        self.assertEqual(self.query(dict(self.claim, extra=True)), [])

    def test_empty(self):
        self.store.search_chunks.return_value = []
        self.assertEqual(self.query(self.claim), [])
        self.gen.generate.assert_not_called()


if __name__ == "__main__":
    unittest.main()
