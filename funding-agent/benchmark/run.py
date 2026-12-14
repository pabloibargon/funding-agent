"""Run frozen funding-agent benchmark tasks."""

import argparse
import json
from contextlib import ExitStack
from pathlib import Path

import numpy as np
from crawlstr.ai.decision import DecisionClient
from crawlstr.ai.embedding import EmbeddingModel
from crawlstr.ai.generation import GenerationClient

from funding.config import Config
from funding.eligibility import Condition, assess
from funding.matching import evaluate
from funding.qa import OpportunityQA
from funding.store import SourceChunk

from .report import save

ROOT = Path(__file__).parent


def rows(name, data=ROOT / "data"):
    return [
        json.loads(line)
        for line in (data / f"{name}.jsonl").read_text(encoding="utf-8").splitlines()
    ]


class FrozenStore:
    def __init__(self, corpus):
        self.corpus = {r["id"]: r for r in corpus}

    def search_chunks(
        self, record_id: int, embedding: list[float], limit: int
    ) -> list[SourceChunk]:
        row = self.corpus[record_id]
        return [
            {
                "citation_id": "summary",
                "text": row["summary"],
                "url": row["detail_page_url"] or row["source_url"],
                "heading": None,
                "anchor": None,
                "page_start": None,
            }
        ]


def run(selected, config, data=ROOT / "data"):
    corpus = rows("corpus", data)
    with ExitStack() as stack:
        decision = stack.enter_context(DecisionClient.open(config.crawlstr.model))
        if selected & {"matching", "qa"}:
            embedder = stack.enter_context(
                EmbeddingModel.open(config.crawlstr.embedding)
            )
        if "qa" in selected:
            generator = stack.enter_context(
                GenerationClient.open(config.crawlstr.generation)
            )
        if "eligibility" in selected:
            for case in rows("eligibility", data):
                condition = Condition(
                    case["id"], case["record_id"], {"span": case["condition"]}
                )
                result = assess(
                    condition,
                    [condition],
                    case["profile"],
                    decision,
                    config.decision_threshold,
                )
                yield dict(
                    task="eligibility",
                    **case,
                    predicted=result["status"],
                    probabilities=result["probabilities"],
                )
        if "matching" in selected:
            matrix = np.asarray(
                embedder.embed([r["summary"] for r in corpus]), dtype=float
            )
            norms = np.linalg.norm(matrix, axis=1)
            if not np.all(np.isfinite(norms) & (norms > 0)):
                raise ValueError("Invalid corpus embeddings")
            matrix /= norms[:, None]
            for case in rows("matching", data):
                vector = np.asarray(
                    embedder.embed([case["description"]])[0], dtype=float
                )
                norm = np.linalg.norm(vector)
                if not np.isfinite(norm) or norm == 0:
                    raise ValueError("Invalid query embedding")
                distances = 1 - matrix @ (vector / norm)
                candidates = []
                for record, distance in zip(corpus, distances, strict=True):
                    excerpt = record["matching_condition"]
                    candidates.append(
                        {
                            **record,
                            "distance": float(distance),
                            "metadata": {config.eligibility_field: [{"span": excerpt}]},
                        }
                    )
                candidates.sort(key=lambda r: (r["distance"], r["id"]))
                shortlist = candidates[: config.top_k]
                semantic_ranking = [r["id"] for r in shortlist]
                ranked = evaluate(shortlist, case["profile"], decision, config)
                yield dict(
                    task="matching",
                    **case,
                    semantic_ranking=semantic_ranking,
                    ranking=[r["id"] for r in ranked],
                    results=ranked,
                )
        if "qa" in selected:
            store = FrozenStore(corpus)
            for case in rows("qa", data):
                answer = OpportunityQA(
                    store, embedder, generator, decision, config, case["record_id"]
                ).answer(case["question"])
                yield dict(
                    task="qa", **case, claims=answer.claims, complete=answer.complete
                )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--tasks",
        nargs="+",
        choices=["eligibility", "matching", "qa"],
        default=["eligibility", "matching", "qa"],
    )
    parser.add_argument("--data", type=Path, default=ROOT / "data")
    parser.add_argument("--config", type=Path)
    parser.add_argument("--output", type=Path, default=ROOT / "latest")
    args = parser.parse_args()
    config = Config.load(args.config) if args.config else Config.load()
    results = []
    args.output.mkdir(parents=True, exist_ok=True)
    checkpoint = args.output / "partial.jsonl"
    with checkpoint.open("w", encoding="utf-8") as stream:
        for result in run(set(args.tasks), config, args.data):
            print(result["task"], result["id"], flush=True)
            print(json.dumps(result, ensure_ascii=False), file=stream, flush=True)
            results.append(result)
    save(args.output, results)
    checkpoint.unlink()


if __name__ == "__main__":
    main()
