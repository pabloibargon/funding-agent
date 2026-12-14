"""Score paired lexical and vector searches against the live grants snapshot."""

import csv
import hashlib
import json
import math
import os
import re
import sys
from collections import Counter
from pathlib import Path
from statistics import mean

HERE = Path(__file__).parent
OUTPUT = HERE.parent / "benchmarks" / "regional"


def write(name, rows):
    (OUTPUT / name).write_text(
        "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows)
    )


def queries(records):
    old = OUTPUT.parent / "crawlstr/data/retrieval.jsonl"
    for case in map(json.loads, old.read_text().splitlines()):
        rid = int(case["id"])
        assert records[rid][0] == case["text"], rid
        for lang, query in case["queries"].items():
            yield rid, case["lang"], lang, query
    urls = (HERE / "urls.txt").read_text().splitlines()
    by_slug = {
        url.rstrip("/").split("/")[-1]: rid
        for rid, (_, url) in records.items()
        if url in urls
    }
    with (HERE / "queries.tsv").open() as f:
        rows = list(csv.DictReader(f, delimiter="\t"))
    assert len(rows) == len(by_slug) == len(urls) == 12
    assert {r["slug"] for r in rows} == set(by_slug)
    for row in rows:
        rid = by_slug[row.pop("slug")]
        target = "eu" if "spri.eus/" in records[rid][1] else "ca"
        assert set(row) == {"eu", "ca", "es", "en"} and all(row.values())
        for lang, query in row.items():
            yield rid, target, lang, query


def tokens(value):
    return re.findall(r"\w+", value.casefold())


# Vector dimension alone cannot guarantee that two embedding spaces agree.
def unit(matrix):
    import numpy as np

    array = np.asarray(matrix, dtype=float)
    norms = np.linalg.norm(array, axis=1)
    if not np.all(np.isfinite(norms) & (norms > 0)):
        raise ValueError("Non-finite or empty embedding")
    return array / norms[:, None]


def score_catalogue(records, tasks, model):
    """Rank the same candidates for each query, always embedding the snapshot afresh."""
    import numpy as np

    docs = {rid: Counter(tokens(text)) for rid, (text, url) in records.items()}
    avg = mean(d.total() for d in docs.values())
    df = Counter(term for doc in docs.values() for term in doc)

    def bm25(query, doc):
        norm = 1.2 * (0.25 + 0.75 * doc.total() / avg)
        return sum(
            math.log1p((len(docs) - df[t] + 0.5) / (df[t] + 0.5))
            * doc[t]
            * 2.2
            / (doc[t] + norm)
            for t in tokens(query)
        )

    fresh = unit(model.embed([text for text, _ in records.values()]))
    ids = list(records)
    predictions = []
    vectors = unit(model.embed([t[-1] for t in tasks]))
    for (rid, target, lang, query), vector in zip(tasks, vectors, strict=True):
        scores = {i: bm25(query, doc) for i, doc in docs.items()}
        lexical = sorted(docs, key=lambda i: -scores[i])
        semantic = [ids[i] for i in np.argsort(-(fresh @ vector), kind="stable")]
        assert len(semantic) == len(docs)
        predictions.append(
            {
                "id": rid,
                "target": target,
                "lang": lang,
                "query": query,
                "lexical": lexical.index(rid) + 1,
                "semantic": semantic.index(rid) + 1,
                "lexical_top": lexical[:3],
                "semantic_top": semantic[:3],
                "matches": scores[rid] > 0,
            }
        )
    return predictions, fresh


def run(store, model):
    records = {
        rid: (text, url)
        for rid, text, url in store.connection.execute(
            "SELECT id, summary, detail_page_url FROM records ORDER BY id"
        )
    }
    tasks = list(queries(records))
    predictions, fresh = score_catalogue(records, tasks, model)
    saved = unit(
        [
            json.loads(r[0])
            for r in store.connection.execute(
                "SELECT summary_embedding::text FROM records ORDER BY id"
            )
        ]
    )
    similarities = (fresh * saved).sum(axis=1)
    ids = list(records)
    OUTPUT.mkdir(exist_ok=True)
    write("predictions.jsonl", predictions)
    write(
        "catalogue.jsonl",
        [
            {
                "id": i,
                "sha256": hashlib.sha256(records[i][0].encode()).hexdigest(),
                "stored_cosine": round(float(sim), 6),
            }
            for i, sim in zip(ids, similarities, strict=True)
        ],
    )
    write(
        "regional.jsonl",
        [
            {"id": i, "url": url, "text": text}
            for i, (text, url) in records.items()
            if url in (HERE / "urls.txt").read_text().splitlines()
        ],
    )


def report():
    rows = list(
        map(json.loads, (OUTPUT / "predictions.jsonl").read_text().splitlines())
    )
    print(
        "# Retrieval on",
        len((OUTPUT / "catalogue.jsonl").read_text().splitlines()),
        "records\n",
    )
    print("| Target | Query | n | BM25 @1 | @3 | MRR | Vector @1 | @3 | MRR |")
    print("|---|---|---:|---:|---:|---:|---:|---:|---:|")
    for targets in ["ca", "eu", "es en", "ca eu", "es en ca eu"]:
        for lang in ["ca", "eu", "es", "en", "all"]:
            group = [
                r
                for r in rows
                if r["target"] in targets.split() and lang in ("all", r["lang"])
            ]
            if not group:
                continue
            values = [targets, lang, str(len(group))]
            for key in ["lexical", "semantic"]:
                values.extend([str(sum(r[key] <= n for r in group)) for n in (1, 3)])
                values.append(f"{mean(1 / r[key] for r in group):.3f}")
            print("| " + " | ".join(values) + " |")


if __name__ == "__main__":
    if sys.argv[1:] == ["--run"]:
        from crawlstr.ai.embedding import EmbeddingModel
        from crawlstr.config import EmbeddingConfig, PostgresConfig
        from crawlstr.records.postgres import PostgresStore

        config = EmbeddingConfig(timeout=300)
        with (
            PostgresStore.open(
                os.getenv("CRAWLSTR_POSTGRES_DSN", PostgresConfig.dsn),
                config.dimensions,
            ) as db,
            EmbeddingModel.open(config) as model,
            db.connection.transaction(),
        ):
            db.connection.execute(
                "SET TRANSACTION ISOLATION LEVEL REPEATABLE READ, READ ONLY"
            )
            run(db, model)
    report()
