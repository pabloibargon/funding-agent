"""Validate the frozen evaluation data before inference (standard library only)."""
import json
from pathlib import Path
from collections import Counter

ROOT = Path(__file__).resolve().parents[2]


def rows(name):
    project = "funding-agent" if name in ("corpus", "eligibility", "matching", "qa") else "crawlstr"
    path = ROOT / "evaluation" / project / "benchmark/data" / (name + ".jsonl")
    data = list(map(json.loads, path.read_text().splitlines()))
    assert len({r["id"] for r in data}) == len(data), name
    return data


def check():
    development = rows("discovery")
    for row in rows("metadata"):
        assert all(row["id"] != d["id"] and row["text"] != d["text"] for d in development)
        actual = Counter((k, row["text"][a:b]) for k, a, b in row["gold_spans"])
        assert actual == Counter((k, v) for k, vs in row["gold"].items() for v in vs)
    for row in rows("evidence"):
        indices = [i for group in row["facts"] for i in group]
        assert len(indices) == len(set(indices))
        assert all(0 <= i < sum(map(len, row["sources"])) for i in indices)
    assert Counter(r["accept"] for r in rows("records")) == {True: 18, False: 18}
    assert all(set(r["queries"]) == {"es", "en"} for r in rows("retrieval"))
    corpus = {r["id"]: r for r in rows("corpus")}
    for i, record in corpus.items():
        assert record["matching_condition"] in record["summary"]
        cases = [r for r in rows("eligibility") if r["record_id"] == i]
        assert sorted(r["gold"] for r in cases) == ["not_applicable", "not_satisfied", "satisfied", "undetermined"]
    for row in rows("eligibility"):
        assert row["condition"] in corpus[row["record_id"]]["summary"]
    for row in rows("matching"):
        assert len(row["relevant"]) == 1 and row["relevant"][0] in corpus
    for row in rows("qa"):
        assert row["record_id"] in corpus and type(row["answerable"]) is bool and row["reference"]


if __name__ == "__main__":
    check()
