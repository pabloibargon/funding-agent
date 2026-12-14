"""Reproduce the supplementary deadline and application tables without inference."""
from collections import Counter
import json
from pathlib import Path
import sys


def rows(path):
    return [json.loads(line) for line in path.read_text().splitlines()]


def closing_dates(path):
    metadata = {r["id"]: r for r in rows(path.parent / "data/metadata.jsonl")}
    days = full = total = 0
    for case in rows(path):
        if case["task"] != "discovered":
            continue
        row = metadata[case["id"]]
        for field, a, b in case["predicted"]:
            if field != "closing date":
                continue
            total += 1
            text = row["text"][a:b]
            for label, start, end in row["gold_spans"]:
                if label == "deadline" and a == start:
                    day = " ".join(row["text"][start:end].split()[:3])
                    days += text == day or text.startswith(day + " ")
                    full += b == end
                    break
    print("Closing date: total, correct day, exact interval", total, days, full)


def application(path):
    cases = rows(path)
    decisions = [r for r in cases if r["task"] == "eligibility"]
    labels = ["satisfied", "not_satisfied", "undetermined", "not_applicable"]
    print("Gold / prediction", *labels)
    for label in labels:
        counts = Counter(r["predicted"] for r in decisions if r["gold"] == label)
        print(label, *(counts[k] for k in labels))
    for threshold in (0.0, 0.7):
        def status(row):
            probs = row["probabilities"]
            label = max(probs, key=probs.get)
            return label if probs[label] >= threshold else "undetermined"

        if threshold == 0.7:
            assert all(status(r) == r["predicted"] for r in decisions)
        print("Threshold", threshold, "correct", sum(status(r) == r["gold"] for r in decisions))
        for label in labels:
            tp = sum(status(r) == r["gold"] == label for r in decisions)
            n = sum((status(r) == label) + (r["gold"] == label) for r in decisions)
            print(label, f"F1 {2 * tp / max(n, 1):.1%}")
    for row in cases:
        if row["task"] == "matching":
            target, = row["relevant"]
            print(row["id"], *(row[key].index(target) + 1 if target in row[key] else None
                                for key in ("semantic_ranking", "ranking")))


if __name__ == "__main__":
    root = Path(__file__).parent / "benchmarks"
    closing_dates(root / "crawlstr/predictions.jsonl")
    application(Path(sys.argv[1]) if len(sys.argv) > 1 else root / "funding-agent/predictions.jsonl")
