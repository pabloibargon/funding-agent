"""Re-run paired retrieval on the same 494 summaries, with 18 targets in four languages."""

import hashlib
import json
import os
import sys
from pathlib import Path

import psycopg
from crawlstr.ai.embedding import EmbeddingModel
from crawlstr.config import EmbeddingConfig, PostgresConfig

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1]))
from regional.evaluate import score_catalogue


def main():
    dsn = os.getenv("CRAWLSTR_POSTGRES_DSN", PostgresConfig.dsn)
    with psycopg.connect(dsn) as db:
        records = {
            rid: (text, url)
            for rid, text, url in db.execute(
                "SELECT id, summary, detail_page_url FROM records ORDER BY id"
            )
        }
    archived = [
        json.loads(line)
        for line in (HERE.parent / "regional/catalogue.jsonl").read_text().splitlines()
    ]
    digests = {
        key: hashlib.sha256(text.encode()).hexdigest()
        for key, (text, _) in records.items()
    }
    if digests != {r["id"]: r["sha256"] for r in archived}:
        raise ValueError("Database summaries differ from the frozen catalogue")
    tasks = []
    for line in (HERE / "crawlstr/data/retrieval.jsonl").read_text().splitlines():
        case = json.loads(line)
        rid = int(case["id"])
        assert records[rid][0] == case["text"]
        for lang, query in case["queries"].items():
            tasks.append((rid, case["lang"], lang, query))
    with EmbeddingModel.open(EmbeddingConfig(timeout=600)) as model:
        predictions, _ = score_catalogue(records, tasks, model)
    (HERE / "catalogue.jsonl").write_text(
        "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in predictions)
    )


if __name__ == "__main__":
    main()
