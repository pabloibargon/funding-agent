"""Deterministic tests of the funding application, without live model services."""

from dataclasses import replace

import httpx
import pytest

from crawlstr.decision import DecisionClient
from funding.clustering import cluster_conditions
from funding.conditions import conditions
from funding.config import Settings
from funding.generation import Generator
from funding.matching import evaluate, recommendations, refine, retrieve
from funding.qa import ABSTENTION, answer
from funding.questionnaire import (
    batches, followup_questions, generate_questionnaire, general_questions, profile_answers,
)


@pytest.fixture
def settings():
    return replace(Settings.load(), workers=2, general_questions=1, followup_questions=2)


def record(record_id, texts, distance=0.2):
    return {"id": record_id, "summary": f"Research call {record_id}", "source_url": "https://example.org/calls",
            "detail_page_url": f"https://example.org/calls/{record_id}", "distance": distance,
            "metadata": {"Eligibility criteria": [
                {"span": text, "source": {"kind": "summary"}, "chunk_id": None,
                 "covered": [], "found": 0.9, "relevance": 0.9} for text in texts
            ]}}


class Embedder:
    def embed(self, texts):
        return [[1.0, 0.0] if "country" in text.lower() else [0.0, 1.0] for text in texts]


class QuestionGenerator:
    def generate(self, instructions, data, schema):
        texts = data["conditions"]
        question = "Where is your organization established?" if "country" in texts[0]["statement"].lower() else "How many employees do you have?"
        return {"questions": [{"question": question, "condition_indices": [t["index"] for t in texts]}], "not_askable": []}


class Decision:
    def probabilities(self, state, criteria, instructions):
        if "supported" in criteria:
            return {"supported": 0.95, "unsupported": 0.05}
        span = state["target"]["span"]
        answers = state["applicant"]["answers"]
        if "UK" in span and "Spain" in answers.values():
            choice = "not_satisfied"
        elif "country" in span.lower() and "Spain" in answers.values():
            choice = "satisfied"
        elif "employees" in span and "20" in answers.values():
            choice = "satisfied"
        else:
            choice = "undetermined"
        return {key: 0.91 if key == choice else 0.03 for key in criteria}


def test_original_conditions_are_unchanged_and_ids_are_content_addressed(settings):
    row = record(1, ["Country must be Spain"])
    extracted = conditions(row, settings.eligibility_field)
    assert extracted[0].evidence is row["metadata"][settings.eligibility_field][0]
    assert conditions(row, settings.eligibility_field)[0].id == extracted[0].id
    assert conditions(record(2, ["Country must be Spain"]), settings.eligibility_field)[0].id != extracted[0].id
    assert conditions(record(1, ["Country must be UK"]), settings.eligibility_field)[0].id != extracted[0].id
    assert conditions({"id": 1, "metadata": None}, settings.eligibility_field) == []


def test_pure_clustering_keeps_all_record_links_and_singletons(settings):
    rows = [record(1, ["Country must be Spain", "20 employees"]), record(2, ["Country must be UK"]), record(3, ["Country must be Spain"])]
    items = [c for row in rows for c in conditions(row, settings.eligibility_field)]
    clusters = cluster_conditions(items, Embedder(), settings.cluster_distance)
    assert sorted(map(len, clusters)) == [1, 3]
    assert {c.id for group in clusters for c in group} == {c.id for c in items}
    assert cluster_conditions([], Embedder(), .35) == []
    assert cluster_conditions(items[:1], Embedder(), .35) == [items[:1]]


def test_questionnaire_to_matching_and_refinement(settings):
    rows = [record(1, ["Country must be Spain", "20 employees"]), record(2, ["Country must be UK"]),
            record(3, ["Country must be Spain"]), record(4, [])]
    items = [c for row in rows for c in conditions(row, settings.eligibility_field)]
    # Force multiple generation batches; exact question dedup must merge links.
    settings = replace(settings, cluster_batch_size=1)
    questionnaire = generate_questionnaire(items, len(rows), Embedder(), QuestionGenerator(), settings)
    assert len(questionnaire["clusters"]) == 2
    assert len(questionnaire["questions"]) == 2
    assert not questionnaire["unmapped"]
    general = general_questions(questionnaire, settings)[0]
    assert general["record_ids"] == [1, 2, 3]
    assert general["coverage"] == .75
    answers = {general["id"]: "Spain"}
    profile = {"description": "Research", "answers": profile_answers(questionnaire, answers)}
    results = evaluate(rows, profile, Decision(), settings)
    by_id = {r["id"]: r for r in results}
    assert by_id[1]["status"] == "uncertain"
    assert by_id[2]["status"] == "ineligible"
    assert by_id[3]["status"] == "eligible"
    assert by_id[4]["status"] == "uncertain"
    assert by_id[3]["score"] > by_id[1]["score"] > by_id[4]["score"]
    assert {r["id"] for r in recommendations(results)} == {1, 3, 4}
    followups = followup_questions(questionnaire, results, set(answers), 5)
    assert len(followups) == 1
    assert followups[0]["affected_records"] == [1]
    answers[followups[0]["id"]] = "20"
    profile["answers"] = profile_answers(questionnaire, answers)
    updated = refine(results, followups, profile, Decision(), settings)
    assert next(r for r in updated if r["id"] == 1)["status"] == "eligible"
    assert not followup_questions(questionnaire, updated, set(answers), 5)
    assert next(r for r in updated if r["id"] == 3) is by_id[3]


def test_low_confidence_rejection_is_uncertain(settings):
    class Ambiguous:
        def probabilities(self, *args, **kwargs):
            return {"satisfied": .12, "not_satisfied": .55, "not_applicable": .03, "undetermined": .30}
    result = evaluate([record(1, ["Country must be UK"])], {"answers": {}}, Ambiguous(), settings)[0]
    assert result["status"] == "uncertain"
    assert recommendations([result]) == [result]


def test_unmapped_and_invalid_question_indices(settings):
    class Empty:
        def generate(self, *args):
            return {"questions": [], "not_askable": []}
    items = conditions(record(1, ["Country must be Spain"]), settings.eligibility_field)
    artifact = generate_questionnaire(items, 1, Embedder(), Empty(), settings)
    assert artifact["unmapped"] == [items[0].id]
    class Invalid:
        def generate(self, *args):
            return {"questions": [{"question": "Where?", "condition_indices": [8]}], "not_askable": []}
    with pytest.raises(RuntimeError, match="indices"):
        generate_questionnaire(items, 1, Embedder(), Invalid(), settings)
    assert list(batches(["a", "bb", "ccc"], 10, 3)) == [["a", "bb"], ["ccc"]]


def test_retrieval_uses_original_embedding_and_candidate_limit(settings):
    class Store:
        def search(self, embedding, limit):
            assert embedding == [1., 0.]
            assert limit == 100
            return [record(1, [])]
    assert retrieve(Store(), Embedder(), "country", settings.top_k)[0]["id"] == 1


@pytest.mark.parametrize("kind", ["valid", "invented_id", "invented_quote", "unsupported", "empty"])
def test_qa_verification(settings, kind):
    class Store:
        def search_chunks(self, record_id, embedding, limit):
            assert record_id == 7
            assert limit == settings.qa_chunks
            return [{"citation_id": "document:2:0", "text": "Applicants must have 20 employees.",
                     "url": "https://example.org/rules.pdf", "heading": "Rules", "anchor": None,
                     "page_start": 4, "page_end": 4}]
    class AnswerGenerator:
        def generate(self, *args):
            claim = {"claim": "The call requires 20 employees.", "citation_id": "document:2:0",
                     "quote": "Applicants must have 20 employees."}
            if kind == "invented_id":
                claim["citation_id"] = "bad"
            if kind == "invented_quote":
                claim["quote"] = "100 employees"
            return {"claims": [] if kind == "empty" else [claim]}
    class Verify:
        def probabilities(self, *args, **kwargs):
            return {"supported": .4, "unsupported": .6} if kind == "unsupported" else {"supported": .95, "unsupported": .05}
    result = answer(Store(), Embedder(), AnswerGenerator(), Verify(), settings, 7, "How many employees?")
    if kind == "valid":
        assert result["claims"][0]["url"] == "https://example.org/rules.pdf#page=4"
        assert result["answer"].endswith("[1]")
    else:
        assert result == {"answer": ABSTENTION, "claims": []}


def test_ollama_and_decision_wire_contracts(settings):
    import json
    def generate(request):
        payload = json.loads(request.content)
        assert request.url.path == "/api/chat"
        assert payload["model"] == "lfm3"
        assert payload["format"] == {"type": "object"}
        return httpx.Response(200, json={"message": {"content": '{"claims": []}'}, "done_reason": "stop"})
    with httpx.Client(base_url="http://localhost:11434", transport=httpx.MockTransport(generate)) as http:
        assert Generator(http, settings).generate("instructions", {}, {"type": "object"}) == {"claims": []}
    def decide(request):
        payload = json.loads(request.content)
        assert request.url.path == "/v1/systemone"
        assert json.loads(payload["state"])["target"]["span"] == "Country must be Spain"
        return httpx.Response(200, json={"answers": {"decision": {"choice": "satisfied", "probabilities": {
            "satisfied": .91, "not_satisfied": .03, "not_applicable": .03, "undetermined": .03}}}})
    with httpx.Client(base_url=settings.crawlstr.model.base_url, transport=httpx.MockTransport(decide)) as http:
        result = evaluate([record(1, ["Country must be Spain"])], {"answers": {}}, DecisionClient(http, settings.crawlstr.model), settings)
        assert result[0]["status"] == "eligible"
