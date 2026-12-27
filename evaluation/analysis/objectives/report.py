"""Recalculate navigation, sentence redundancy and cited answers on frozen outputs."""

import json
from pathlib import Path

from funding.qa import source_quote

HERE = Path(__file__).resolve().parent
PANEL = HERE.parent / "benchmarks/panel"


def rows(path):
    return [json.loads(line) for line in path.read_text().splitlines()]


def navigation():
    runs = rows(HERE / "navigation.jsonl")
    assert sorted(run["site"] for run in runs) == ["spri", "ukri", "wellcome"]
    for run in runs:
        site = run["site"]
        pages = json.loads((HERE / f"listings/{site}.json").read_text())["pages"]
        found = run["discovery"]
        replay = run["replay"]
        hits = sum(len(set(gold) & set(actual)) for gold, actual in zip(pages, replay))
        print(
            site,
            "discovery",
            len(set(found) & set(pages[0])),
            "/",
            len(pages[0]),
            "exact",
            found == pages[0],
            "replay",
            hits,
            "/",
            sum(map(len, pages)),
            "pages",
            len(replay),
            "/",
            len(pages),
            "change",
            run["detected"],
            "control",
            run["control"],
        )


def redundancy():
    data = PANEL / "crawlstr"
    blocks = {
        r["id"]: r["representatives"]
        for r in rows(data / "predictions.jsonl")
        if r["task"] == "evidence"
    }
    repeats = total = 0
    for case in rows(data / "data/evidence.jsonl"):
        for group in case["sources"]:
            for sentence in group:
                copies = sum(block.count(sentence) for block in blocks[case["id"]])
                repeats += max(0, copies - 1)
                total += copies
    print("extra occurrences", repeats, "/", total)


def answers():
    data = PANEL / "funding-agent"
    corpus = {r["id"]: r for r in rows(data / "data/corpus.jsonl")}
    reviews = json.loads((HERE / "answers.json").read_text())
    cases = [r for r in rows(data / "predictions.jsonl") if r["task"] == "qa"]
    assert set(reviews) == {r["id"] for r in cases if r["answerable"]}
    correct = abstentions = literal = claims = 0
    for case in cases:
        source = corpus[case["record_id"]]
        checks = [
            claim["url"] == (source["detail_page_url"] or source["source_url"])
            and source_quote(source["summary"], claim["quote"]) is not None
            for claim in case["claims"]
        ]
        literal += sum(checks)
        claims += len(checks)
        if case["answerable"]:
            index, _ = reviews[case["id"]]
            correct += index is not None and checks[index - 1]
        else:
            abstentions += not checks
    print("literal quotes", literal, "/", claims)
    print("requested fact", correct, "/", len(reviews))
    print("abstentions", abstentions, "/", len(cases) - len(reviews))


if __name__ == "__main__":
    navigation()
    redundancy()
    answers()
