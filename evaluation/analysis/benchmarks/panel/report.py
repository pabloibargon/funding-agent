"""Check the frozen annotations and tabulate paired results without model calls."""

import argparse
import hashlib
import json
import random
import sys
from collections import Counter
from pathlib import Path
from statistics import mean
from urllib.parse import urlparse

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]))

from evidence import evaluate

PORTALS = {
    "www.subvenciones.gob.es": ("BDNS", "es"),
    "www.ukri.org": ("UKRI", "en"),
    "wellcome.org": ("Wellcome", "en"),
    "ec.europa.eu": ("EU", "en"),
    "www.accio.gencat.cat": ("ACCIÓ", "ca"),
    "www.spri.eus": ("SPRI", "eu"),
}
SOURCES = [name for name, _ in PORTALS.values()]
FUNDING = {"corpus", "matching", "eligibility", "qa"}


def read(path):
    return [json.loads(line) for line in (HERE / path).read_text().splitlines()]


def inputs(name):
    project = "funding-agent" if name in FUNDING else "crawlstr"
    return read(f"{project}/data/{name}.jsonl")


def portal(url):
    return PORTALS[urlparse(url).hostname]


def check():
    for line in (HERE / "inputs.sha256").read_text().splitlines():
        digest, path = line.split()
        assert hashlib.sha256((HERE / path).read_bytes()).hexdigest() == digest, path
    corpus = {r["id"]: r for r in inputs("corpus")}
    for name, n in {
        "records": 6,
        "metadata": 3,
        "discovery": 3,
        "retrieval": 3,
        "evidence": 4,
        "corpus": 2,
        "eligibility": 8,
        "matching": 2,
        "qa": 4,
    }.items():
        rows = inputs(name)
        assert len({r["id"] for r in rows}) == len(rows), name
        counts = Counter()
        for row in rows:
            origin = corpus[row["record_id"]] if "record_id" in row else row
            source, language = portal(origin.get("source") or origin["source_url"])
            assert language == row["lang"]
            counts[source] += 1
        assert counts == {s: n for s in SOURCES}, name

    heldout = {r["id"]: r for r in inputs("metadata")}
    assert set(heldout).isdisjoint(r["id"] for r in inputs("discovery"))
    assert {r["text"] for r in inputs("discovery")}.isdisjoint(
        r["text"] for r in heldout.values()
    )
    for r in heldout.values():
        gold = Counter((k, v) for k, values in r["gold"].items() for v in values)
        assert gold == Counter((k, r["text"][a:b]) for k, a, b in r["gold_spans"])
    for r in inputs("retrieval"):
        assert r["text"] == heldout[r["id"]]["text"]
        assert set(r["queries"]) == {"ca", "eu", "es", "en"} and all(
            r["queries"].values()
        )
    for source in SOURCES:
        records = [r for r in inputs("records") if portal(r["source"])[0] == source]
        assert Counter(r["accept"] for r in records) == {True: 3, False: 3}
        assert len({r["text"] for r in records}) == 6
        passages = [r for r in inputs("evidence") if portal(r["source"])[0] == source]
        assert sum(not p["facts"] for p in passages) == 1
        assert any(len(s) > 1 for p in passages for s in p["sources"])
        for p in passages:
            ids = [i for group in p["facts"] for i in group]
            assert len(ids) == len(set(ids)) and all(p["facts"])
            assert all(0 <= i < sum(map(len, p["sources"])) for i in ids)

    for i, record in corpus.items():
        assert record["summary"].startswith(heldout[str(i)]["text"])
        assert record["matching_condition"] in record["summary"]
        cases = [r for r in inputs("eligibility") if r["record_id"] == i]
        assert sorted(c["gold"] for c in cases) == [
            "not_applicable",
            "not_satisfied",
            "satisfied",
            "undetermined",
        ]
        assert all(c["condition"] in record["summary"] for c in cases)
        assert [r["relevant"] for r in inputs("matching") if r["record_id"] == i] == [
            [i]
        ]
        qa = [r for r in inputs("qa") if r["record_id"] == i]
        assert sorted(q["answerable"] for q in qa) == [False, True]
        assert all(q["answerable"] == bool(q["reference"]) for q in qa)


def verified_results():
    crawl = read("crawlstr/predictions.jsonl")
    funding = read("funding-agent/predictions.jsonl")
    large = read("catalogue.jsonl")
    expected = Counter()
    for task, name in {
        "boundaries": "evidence",
        "records": "records",
        "statements": "evidence",
        "raw_facts": "evidence",
        "evidence": "evidence",
        "fixed": "metadata",
        "discovered": "metadata",
    }.items():
        expected.update((task, r["id"], r["source"], r["lang"]) for r in inputs(name))
    targets = inputs("retrieval")
    expected.update({("schema", r["source"], r["source"], r["lang"]) for r in targets})
    expected.update(
        ("retrieval", r["id"], r["source"], lang)
        for r in targets
        for lang in r["queries"]
    )
    assert (
        Counter((r["task"], r["id"], r["source"], r["lang"]) for r in crawl) == expected
    )
    assert Counter((r["id"], r["lang"], r["query"]) for r in large) == Counter(
        (int(r["id"]), lang, q) for r in targets for lang, q in r["queries"].items()
    )
    assert Counter((r["task"], r["id"]) for r in funding) == Counter(
        (task, r["id"]) for task in FUNDING - {"corpus"} for r in inputs(task)
    )
    corpus = {r["id"]: r for r in inputs("corpus")}
    urls = {int(r["id"]): r["source"] for r in targets}
    for r in crawl:
        r["portal"] = portal(r["source"])[0]
    for r in large:
        r["portal"] = portal(urls[r["id"]])[0]
    for r in funding:
        record = corpus[r["record_id"]]
        r["portal"] = portal(record["source_url"])[0]
        if r["task"] == "matching":
            for key in ["ranking", "semantic_ranking"]:
                assert sorted(r[key]) == sorted(corpus)
        if r["task"] == "qa":
            assert all(c["quote"] in record["summary"] for c in r["claims"])
    return crawl + funding, large


def fraction(rows, predicate):
    return f"{sum(predicate(r) for r in rows)}/{len(rows)}"


def table(headers, rows, *, last=False):
    print("| " + " | ".join(headers) + " |")
    print("|---" + "|---:" * (len(headers) - 1) + "|")
    for row in rows:
        print("| " + " | ".join(row) + " |")
    if not last:
        print()


def paired_search(rows):
    # The four translations of a target are one sampling unit.
    strata = {}
    for source in SOURCES:
        targets = {r["id"] for r in rows if r["portal"] == source}
        strata[source] = [
            mean(
                (r["semantic"] == 1) - (r["lexical"] == 1)
                for r in rows
                if r["id"] == rid
            )
            for rid in sorted(targets)
        ]
    rng = random.Random(42)
    samples = sorted(
        100
        * mean(
            value
            for values in strata.values()
            for value in rng.choices(values, k=len(values))
        )
        for _ in range(10000)
    )
    print(
        "Paired lead at rank 1, in percentage points, resampling targets within each source."
    )
    print(
        f"10,000 replicates, seed 42. Percentiles 2.5 and 97.5: {samples[250]:.1f} and {samples[9750]:.1f}.\n"
    )
    previous = {
        (r["id"], r["lang"], r["query"]): r["semantic"]
        for r in read("../regional/predictions.jsonl")
    }
    shared = [
        (r["semantic"], previous[key])
        for r in rows
        if (key := (r["id"], r["lang"], r["query"])) in previous
    ]
    print(
        f"Repeated queries at identical vector rank: {sum(a == b for a, b in shared)}/{len(shared)}.\n"
    )
    by_id = {int(r["id"]): portal(r["source"])[0] for r in inputs("retrieval")}
    for r in read("../regional/regional.jsonl"):
        by_id[r["id"]] = portal(r["url"])[0]
    misses = Counter(
        by_id.get(r["semantic_top"][0], "other")
        for r in rows
        if r["lang"] == "eu" and r["semantic"] != 1
    )
    print(
        "First result for Basque queries missing the reference at rank one: "
        + ", ".join(f"{key} {n}" for key, n in sorted(misses.items()))
        + ".\n"
    )


def report():
    cases, large = verified_results()
    gold = {r["id"]: r for r in inputs("evidence")}
    extraction, funding, retrieval = [], [], []
    for name in [*SOURCES, "All"]:

        def group(task, name=name):
            return [
                r for r in cases if r["task"] == task and name in ("All", r["portal"])
            ]

        def hits(task):
            return fraction(group(task), lambda row: row["gold"] == row["predicted"])

        def targets_found(task):
            matches = total = 0
            for r in group(task):
                gold_counts = Counter(map(str, r["gold"]))
                matches += (gold_counts & Counter(map(str, r["predicted"]))).total()
                total += gold_counts.total()
            return f"{matches}/{total}"

        def sentence_coverage(task):
            scores = [
                evaluate(gold[r["id"]], r["representatives"]) for r in group(task)
            ]
            covered, _, missed = map(sum, zip(*scores))
            return f"{covered}/{covered + missed}"

        extraction.append(
            [
                name,
                hits("records"),
                targets_found("boundaries"),
                targets_found("fixed"),
                targets_found("discovered"),
                targets_found("evidence"),
                sentence_coverage("raw_facts"),
                sentence_coverage("evidence"),
            ]
        )
        matching = group("matching")
        qa = group("qa")
        funding.append(
            [
                name,
                hits("eligibility"),
                *(
                    fraction(matching, lambda r, key=key: r[key][0] in r["relevant"])
                    for key in ["semantic_ranking", "ranking"]
                ),
                fraction(
                    [r for r in qa if r["answerable"]], lambda r: bool(r["claims"])
                ),
                fraction(
                    [r for r in qa if not r["answerable"]], lambda r: not r["claims"]
                ),
            ]
        )
        searches = [r for r in large if name in ("All", r["portal"])]
        retrieval.append(
            [
                name,
                fraction(group("retrieval"), lambda r: r["rank"] == 1),
                *(
                    fraction(searches, lambda r, k=k, n=n: r[k] <= n)
                    for k in ["lexical", "semantic"]
                    for n in [1, 3]
                ),
            ]
        )
    print("# Six-source evaluation\n")
    print(
        "Record accuracy and recall of annotated boundaries, spans, exact facts and whole sentences.\n"
    )
    table(
        [
            "Source",
            "Records",
            "Boundaries",
            "Fixed",
            "Discovered",
            "Facts",
            "Sentences before filtering",
            "Sentences retained",
        ],
        extraction,
    )
    print(
        "Retrieval in the small panel and the full catalogue. Each target has four queries.\n"
    )
    table(
        [
            "Source",
            "Vector @1 of 18",
            "BM25 @1 of 494",
            "BM25 @3",
            "Vector @1 of 494",
            "Vector @3",
        ],
        retrieval,
    )
    table(
        ["Query language", "BM25 @1", "BM25 @3", "Vector @1", "Vector @3"],
        [
            [
                lang,
                *(
                    fraction(
                        [r for r in large if r["lang"] == lang],
                        lambda r, k=k, n=n: r[k] <= n,
                    )
                    for k in ["lexical", "semantic"]
                    for n in [1, 3]
                ),
            ]
            for lang in ["ca", "eu", "es", "en"]
        ],
    )
    paired_search(large)
    print(
        "Per-condition accuracy, first-place matches and response behaviour on the supplied excerpts.\n"
    )
    table(
        [
            "Source",
            "Eligibility",
            "Semantic",
            "Hybrid",
            "Answered when present",
            "Abstained when missing",
        ],
        funding,
        last=True,
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Only validate the inputs")
    args = parser.parse_args()
    check()
    if not args.check:
        report()
