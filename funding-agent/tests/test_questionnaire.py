from funding.eligibility import Condition
from funding.questionnaire import (
    Candidate,
    consolidate,
    followup_questions,
    profile_answers,
    rank_general,
)


def test_consolidation_does_not_infer_transitive_coverage(rules):
    candidates = [
        Candidate("Where are your facilities?", "locations", 3, 3, {rules[0].id}),
        Candidate("Which regions do you operate in?", "regions", 2, 2, {rules[1].id}),
        Candidate("Do you export?", "exports", 2, 2, {rules[2].id}),
    ]
    result = consolidate(candidates, {(0, 1), (1, 2)})
    assert [(c.field, c.condition_ids) for c in result] == [
        ("locations", {rules[0].id, rules[1].id}),
        ("exports", {rules[2].id}),
    ]
    assert candidates[0].condition_ids == {rules[0].id}


def test_general_questions_require_distinct_rule_sets_and_broad_scope(rules):
    duplicate = Condition("copy", 88, rules[2].evidence)
    repeat = Candidate(
        "Have you exported?", "exports", 3, 3, {rules[2].id, duplicate.id}
    )
    shared = Candidate(
        "What does your business do?", "activity", 3, 3, {rules[0].id, rules[2].id}
    )
    narrow = Candidate(
        "Did you export last May?", "may", 3, 1, {rules[1].id, rules[2].id}
    )
    assert rank_general([repeat, shared, narrow], [*rules, duplicate], 5) == [shared]


def test_followups_count_records_once_and_exclude_disqualified_opportunities():
    results = [
        {
            "id": 12,
            "status": "preliminarily_eligible",
            "conditions": [
                {"id": "a", "status": "undetermined"},
                {"id": "b", "status": "undetermined"},
            ],
        },
        {
            "id": 14,
            "status": "preliminarily_eligible",
            "conditions": [{"id": "c", "status": "undetermined"}],
        },
        {
            "id": 16,
            "status": "ineligible",
            "conditions": [{"id": "d", "status": "undetermined"}],
        },
    ]
    bank = [
        {"id": 1, "condition_ids": ["a", "b"], "coverage": 50},
        {"id": 2, "condition_ids": ["a", "c"], "coverage": 2},
        {"id": 3, "condition_ids": ["d"], "coverage": 80},
    ]
    assert followup_questions(bank, results, set(), 1) == [bank[1]]
    assert followup_questions(bank, results, {2}, 3) == [bank[0]]


def test_profile_ignores_empty_and_stale_answers():
    bank = [{"id": 1, "question": "Sector?"}, {"id": 2, "question": "Regió?"}]
    assert profile_answers(bank, {1: "Indústria", 2: "  ", 3: "old"}) == {
        "Sector?": "Indústria"
    }
