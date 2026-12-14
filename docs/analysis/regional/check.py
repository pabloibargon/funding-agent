"""Integrity checks for the archived regional experiment."""

import csv
import hashlib
import json
from collections import Counter
from pathlib import Path

HERE = Path(__file__).parent
OUTPUT = HERE.parent / "benchmarks/regional"


def read(name):
    return list(map(json.loads, (OUTPUT / f"{name}.jsonl").read_text().splitlines()))


def check():
    catalogue = {r["id"]: r["sha256"] for r in read("catalogue")}
    assert len(catalogue) == 494
    new = read("regional")
    assert {r["url"] for r in new} == set((HERE / "urls.txt").read_text().splitlines())
    by_slug = {r["url"].rstrip("/").split("/")[-1]: r["id"] for r in new}
    with (HERE / "queries.tsv").open() as f:
        queries = {
            (by_slug[r["slug"]], lang): r[lang]
            for r in csv.DictReader(f, delimiter="\t")
            for lang in ("ca", "eu", "es", "en")
        }
    assert len(queries) == 48
    old = list(
        map(
            json.loads,
            (OUTPUT.parent / "crawlstr/data/retrieval.jsonl").read_text().splitlines(),
        )
    )
    queries.update(
        {(int(r["id"]), lang): q for r in old for lang, q in r["queries"].items()}
    )
    for r in new + old:
        assert hashlib.sha256(r["text"].encode()).hexdigest() == catalogue[int(r["id"])]
    results = read("predictions")
    assert len(results) == len(queries) == 96
    assert {(r["id"], r["lang"]): r["query"] for r in results} == queries
    for r in results:
        for key in ("semantic", "lexical"):
            top = r[key + "_top"]
            assert len(set(top)) == 3 and set(top) <= catalogue.keys()
            assert 1 <= r[key] <= len(catalogue)
            assert (top.index(r["id"]) + 1 if r["id"] in top else 4) == min(r[key], 4)
    audit = read("audit")
    assert Counter(r["lang"] for r in audit) == {"ca": 6, "eu": 6}
    assert {r["id"] for r in audit} == set(by_slug.values())
    for r in audit:
        assert all(1 <= i <= r["html"] for i in r["ranks"].values())


if __name__ == "__main__":
    check()
