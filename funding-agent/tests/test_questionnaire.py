import sys
import unittest
from contextlib import nullcontext
from types import SimpleNamespace
from unittest.mock import Mock, patch

from funding import __main__ as cli
from funding.config import Config
from funding.eligibility import Condition
from funding.questionnaire import (
    Candidate, DISCOVER, FORMULATE, PAIR, answer_relations, consolidate,
    formulate, followup_questions, generate_questionnaire, rank_general,
)


def condition(cid, record, text):
    return Condition(cid, record, {"span": text})


class FakeEmbedding:
    def embed(self, texts):
        return [[1.0, i + 1.0] for i, _ in enumerate(texts)]


class FakeGenerator:
    def __init__(self):
        self.discovery = []

    def generate(self, data, schema, *, instructions, options):
        if instructions == DISCOVER:
            self.discovery.append(data)
            return {"fields": {"country": ["country"], "UK": ["registered in UK"],
                               "deadline": ["deadline"], "size": ["size"]}[data]}
        if instructions == FORMULATE:
            output = {}
            for row in data["excerpts"]:
                for prop in row["proposals"]:
                    q, quality, broadness = {
                        "country": ("Where are you registered?", 3, 3),
                        "registered in UK": ("Are you registered in the UK?", 3, 2),
                        "deadline": ("", 0, 0),
                        "size": ("What is the size of your organisation?", 3, 3),
                    }[prop["field"]]
                    output[prop["id"]] = {"question": q, "field": prop["field"] if q else "",
                                          "quality": quality, "broadness": broadness}
            return output
        if instructions == PAIR:
            result = {}
            for key, pair in data.items():
                a, b = pair["a"]["field"], pair["b"]["field"]
                result[key] = {("country", "registered in UK"): "a_answers_b",
                               ("registered in UK", "country"): "b_answers_a"}.get((a, b), "separate")
            return result
        raise AssertionError(instructions)


class QuestionnaireTests(unittest.TestCase):
    def test_pipeline_preserves_links_and_drops_noise(self):
        items = [condition("a", 1, "country"), condition("b", 2, "country"),
                 condition("c", 2, "size"), condition("d", 3, "UK"),
                 condition("e", 3, "deadline")]
        generator = FakeGenerator()
        rows = generate_questionnaire(items, FakeEmbedding(), generator, Config.load())
        self.assertEqual(len(generator.discovery), 4)
        self.assertEqual(rows, [
            {"question": "Where are you registered?", "condition_ids": ["a", "b", "d"], "is_general": True},
            {"question": "What is the size of your organisation?", "condition_ids": ["c"], "is_general": False},
        ])

    def test_no_transitive_absorption(self):
        candidates = [Candidate(q, q, 3, 3, {q}) for q in ("a", "b", "c")]
        rows = consolidate(candidates, {(0, 1), (1, 2)})
        self.assertEqual([(r.question, r.condition_ids) for r in rows], [("a", {"a", "b"}), ("c", {"c"})])
        self.assertEqual(candidates[0].condition_ids, {"a"})

    def test_record_duplicates_and_narrow_questions_not_general(self):
        items = [condition("a", 1, "x"), condition("b", 2, "x"),
                 condition("c", 3, "y"), condition("d", 4, "z")]
        candidates = [Candidate("duplicate records", "x", 3, 3, {"a", "b"}),
                      Candidate("narrow", "y", 3, 1, {"c", "d"}),
                      Candidate("broad", "z", 3, 3, {"a", "c"})]
        self.assertEqual(rank_general(candidates, items, 5), [candidates[2]])
        self.assertEqual(rank_general(candidates, items, 0), [])

    def test_exact_duplicate_broadness_and_links(self):
        generator = Mock()
        generator.generate.return_value = {
            "A1": {"question": "What is your type?", "field": "type", "quality": 3, "broadness": 3},
            "A2": {"question": "What is your type?", "field": "type", "quality": 2, "broadness": 1},
            "A3": {"question": "What is your type?", "field": "type", "quality": 1, "broadness": 3},
        }
        result = formulate([("x", "type", {"a"}), ("y", "type", {"b"}), ("z", "type", {"c"})], generator)
        self.assertEqual(result, [Candidate("What is your type?", "type", 3, 1, {"a", "b"})])

    def test_malformed_generation_fails(self):
        generator = Mock()
        generator.generate.return_value = {}
        with self.assertRaises(ValueError):
            formulate([("x", "type", {"a"})], generator)

    def test_empty_bank_and_unrelated_questions(self):
        self.assertEqual(generate_questionnaire([], FakeEmbedding(), FakeGenerator(), Config.load()), [])
        candidates = [Candidate(q, q, 3, 3, {q}) for q in ("a", "b")]
        self.assertEqual(answer_relations(candidates, FakeEmbedding(), FakeGenerator()), set())
        self.assertEqual(consolidate(candidates, set()), candidates)

    def test_followups_remain_linked_and_skip_attempted(self):
        qs = [{"id": 1, "coverage": 3, "condition_ids": ["a", "b"]},
              {"id": 2, "coverage": 1, "condition_ids": ["b"]},
              {"id": 3, "coverage": 1, "condition_ids": ["c"]}]
        results = [{"id": 10, "status": "uncertain", "conditions": [{"id": "a", "status": "undetermined"}]},
                   {"id": 11, "status": "uncertain", "conditions": [{"id": "b", "status": "undetermined"}]},
                   {"id": 12, "status": "eligible", "conditions": [{"id": "c", "status": "satisfied"}]}]
        self.assertEqual(followup_questions(qs, results, set(), 3), qs[:2])
        self.assertEqual(followup_questions(qs, results, {1}, 3), qs[1:2])

    def test_cli_writes_directly_only_after_success(self):
        items = [condition("a", 1, "country")]
        for mode in ("success", "changed", "failed", "empty"):
            with self.subTest(mode=mode):
                store = Mock()
                store.all_conditions.side_effect = [items if mode != "empty" else [],
                                                     [] if mode == "changed" else items]
                stub_store = SimpleNamespace(store_open=lambda config: nullcontext(store))
                generator = FakeGenerator() if mode != "failed" else Mock(generate=Mock(side_effect=RuntimeError("failure")))
                with (patch.dict(sys.modules, {"funding.store": stub_store}),
                      patch("funding.questionnaire.GenerationClient.open", return_value=nullcontext(generator)),
                      patch("funding.questionnaire.EmbeddingModel.open", return_value=nullcontext(FakeEmbedding())),
                      patch.object(sys, "argv", ["funding", "questionnaire"])):
                    if mode == "success":
                        cli.main()
                        store.save_questionnaire.assert_called_once_with(items, [{
                            "question": "Where are you registered?", "condition_ids": ["a"], "is_general": False}])
                    else:
                        with self.assertRaises(RuntimeError):
                            cli.main()
                        store.save_questionnaire.assert_not_called()


if __name__ == "__main__":
    unittest.main()
