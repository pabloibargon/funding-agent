"""Semantic retrieval, parallel condition decisions and final ranking."""

from concurrent.futures import ThreadPoolExecutor

from .config import Config
from .eligibility import Decision, aggregate, assess, conditions


def evaluate(records: list[dict], profile: dict, client, config: Config) -> list[dict]:
    groups = [conditions(record, config.eligibility_field) for record in records]
    tasks = [(i, c) for i, group in enumerate(groups) for c in group]

    def evaluate_one(task):
        i, condition = task
        return i, assess(
            condition, groups[i], profile, client, config.decision_threshold
        )

    decisions = [[] for _ in records]
    with ThreadPoolExecutor(max_workers=config.workers) as pool:
        for i, result in pool.map(evaluate_one, tasks):
            decisions[i].append(result)
    return rank_records(records, decisions, config.eligibility_weight)


def rank_records(
    records: list[dict], decisions: list[list[Decision]], weight: float
) -> list[dict]:
    """Combine the semantic distances and the per-record eligibility decisions."""
    results = []
    for record, checks in zip(records, decisions, strict=True):
        status, confidence = aggregate(checks)
        semantic = max(0.0, min(1.0, 1 - record["distance"] / 2))
        score = (1 - weight) * semantic + weight * confidence
        results.append(
            {
                **{
                    k: v for k, v in record.items() if k not in {"metadata", "distance"}
                },
                "conditions": [
                    {k: v for k, v in check.items() if k != "probabilities"}
                    for check in checks
                ],
                "status": status,
                "score": score,
            }
        )
    return sorted(results, key=lambda r: (-r["score"], r["id"]))
