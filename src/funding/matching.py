"""Semantic retrieval, parallel condition decisions and final ranking."""

from concurrent.futures import ThreadPoolExecutor

from .conditions import conditions
from .config import Settings
from .eligibility import aggregate, assess


def retrieve(store, embedder, description: str, top_k: int) -> list[dict]:
    # Use the same model and document formatting as the stored summaries.
    return store.search(embedder.embed([description])[0], top_k)


def evaluate(records: list[dict], profile: dict, client, settings: Settings) -> list[dict]:
    groups = [conditions(record, settings.eligibility_field) for record in records]
    tasks = [(i, c) for i, group in enumerate(groups) for c in group]

    def evaluate_one(task):
        i, condition = task
        return i, assess(condition, records[i], groups[i], profile, client, settings.decision_threshold)

    decisions = [[] for _ in records]
    with ThreadPoolExecutor(max_workers=settings.workers) as pool:
        for i, result in pool.map(evaluate_one, tasks):
            decisions[i].append(result)
    results = []
    for record, checks in zip(records, decisions, strict=True):
        status, confidence = aggregate(checks)
        semantic = max(0.0, min(1.0, 1 - record["distance"] / 2))
        score = (1 - settings.eligibility_weight) * semantic + settings.eligibility_weight * confidence
        results.append({**record, "conditions": checks, "status": status,
                        "semantic_score": semantic, "eligibility_confidence": confidence, "score": score})
    return sorted(results, key=lambda r: (-r["score"], r["id"]))


def refine(results: list[dict], questions: list[dict], profile: dict, client, settings: Settings) -> list[dict]:
    affected = {cid for q in questions for cid in q["condition_ids"]}
    # Reassess all conditions of records touched by newly answered questions;
    # their applicability can change together. Keep the original retrieval scores.
    selected = [r for r in results if any(c["id"] in affected for c in r["conditions"])]
    updated = {r["id"]: r for r in evaluate(selected, profile, client, settings)}
    return sorted([updated.get(r["id"], r) for r in results], key=lambda r: (-r["score"], r["id"]))


def recommendations(results: list[dict]) -> list[dict]:
    return [r for r in results if r["status"] != "ineligible"]
