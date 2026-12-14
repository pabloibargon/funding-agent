"""The same decision distributions exercise eligibility, ranking and follow-ups."""

import pytest

from funding.eligibility import aggregate, conditions, interpret
from funding.matching import rank_records
from funding.questionnaire import followup_questions


@pytest.mark.parametrize(
    "first, second, status, confidence",
    [
        ("confirmed", "pending", "preliminarily_eligible", 0.15),
        ("rejected", "missing", "ineligible", 0.0),
        ("pending", "rejected", "ineligible", 0.0),
        ("missing", "missing", "preliminarily_eligible", 0.0),
        ("confirmed", "borderline", "preliminarily_eligible", 0.5),
        ("confirmed", "threshold", "eligible", 0.8),
        ("confirmed", "confirmed", "eligible", 0.92),
        ("irrelevant", "irrelevant", "uncertain", 0.5),
    ],
)
def test_decision_threshold_and_weakest_condition(
    rules, distributions, first, second, status, confidence
):
    checks = [
        interpret(rule, distributions[key], 0.7)
        for rule, key in zip(rules[:2], (first, second), strict=True)
    ]
    actual, score = aggregate(checks)
    assert actual == status
    assert score == pytest.approx(confidence)


def test_absent_metadata_gives_no_decisions(opportunities, config):
    assert conditions(opportunities[2], config.eligibility_field) == []
    assert aggregate([]) == ("uncertain", 0.0)


def test_evidence_identity_survives_json_key_order_and_separates_records(
    opportunities, config
):
    record = opportunities[0]
    groups = record["metadata"][config.eligibility_field]
    original = conditions(record, config.eligibility_field)
    groups.append(dict(reversed(list(groups[0].items()))))
    assert conditions(record, config.eligibility_field) == original
    other = conditions(dict(record, id=99), config.eligibility_field)
    assert {r.id for r in other}.isdisjoint(r.id for r in original)


def test_followup_resolves_pending_requirement(opportunities, rules, distributions):
    confirmed = interpret(rules[0], distributions["confirmed"], 0.7)
    pending = interpret(rules[1], distributions["pending"], 0.7)
    question = {"id": 7, "condition_ids": [pending["id"]], "coverage": 1}
    initial = rank_records(opportunities[:1], [[confirmed, pending]], 0.25)
    assert initial[0]["status"] == "preliminarily_eligible"
    assert followup_questions([question], initial, set(), 3) == [question]
    assert followup_questions([question], initial, {7}, 3) == []
    resolved = interpret(rules[1], distributions["confirmed"], 0.7)
    final = rank_records(opportunities[:1], [[confirmed, resolved]], 0.25)
    assert final[0]["status"] == "eligible"
    assert followup_questions([question], final, set(), 3) == []


def test_hybrid_reranks_and_redacts_internal_fields(
    opportunities, rules, distributions
):
    checks = [
        interpret(rule, distributions[key], 0.7)
        for rule, key in zip(rules, ("missing", "rejected", "confirmed"), strict=True)
    ]
    batches = [checks[:2], checks[2:], []]
    semantic = rank_records(opportunities, batches, 0)
    hybrid = rank_records(opportunities, batches, 0.25)
    assert [r["id"] for r in semantic] == [31, 39, 35]
    assert [r["id"] for r in hybrid] == [35, 31, 39]
    assert [r["score"] for r in hybrid] == pytest.approx([0.83, 0.675, 0.675])
    assert [r["status"] for r in hybrid] == ["eligible", "ineligible", "uncertain"]
    assert all("metadata" not in r and "distance" not in r for r in hybrid)
    assert all("probabilities" not in c for r in hybrid for c in r["conditions"])
    assert "probabilities" in checks[0]


def test_distance_bounds_and_ties_are_stable(opportunities):
    for record, distance in zip(opportunities, [2.01, -0.01, 2.1], strict=True):
        record["distance"] = distance
    ranked = rank_records(opportunities[::-1], [[], [], []], 0)
    assert [(r["id"], r["score"]) for r in ranked] == [(35, 1), (31, 0), (39, 0)]


def test_confirmed_eligibility_can_outweigh_a_small_semantic_lead(
    opportunities, rules, distributions
):
    checks = [
        [
            interpret(rules[0], distributions["borderline"], 0.70),
            interpret(rules[1], distributions["confirmed"], 0.70),
        ],
        [interpret(rules[2], distributions["confirmed"], 0.70)],
    ]
    first, second = rank_records(opportunities[:2], checks, 0.25)
    assert [first["id"], second["id"]] == [35, 31]
    assert [first["score"], second["score"]] == pytest.approx([0.83, 0.80])
    assert second["status"] == "preliminarily_eligible"
