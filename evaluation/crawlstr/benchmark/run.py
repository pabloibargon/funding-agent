"""Run from crawlstr with python -m benchmark.run."""

import argparse
import os
from contextlib import ExitStack
from pathlib import Path

from crawlstr.ai.decision import DecisionClient
from crawlstr.ai.embedding import EmbeddingModel
from crawlstr.ai.generation import GenerationClient
from crawlstr.config import (
    DiscoveryConfig,
    EmbeddingConfig,
    GenerationConfig,
    ModelConfig,
)
from crawlstr.records.schema_discovery import (
    FieldDiscovery,
    MetadataExtractor,
)

from . import tasks
from .report import save

SUITES = ("boundaries", "records", "retrieval", "evidence", "fixed", "discovered")


def evaluate(selected, url, data=tasks.DATA):
    if "boundaries" in selected:
        yield from tasks.boundaries(data)
    with ExitStack() as stack:
        if selected & {"records", "evidence"}:
            decision = stack.enter_context(
                DecisionClient.open(ModelConfig(url + "/v1", "d1:2b", timeout=600))
            )
        if selected & {"retrieval", "evidence"}:
            embedder = stack.enter_context(
                EmbeddingModel.open(EmbeddingConfig(base_url=url, timeout=600))
            )
        if "records" in selected:
            yield from tasks.records(decision, data)
        if "retrieval" in selected:
            yield from tasks.retrieval(embedder, data)
        if "evidence" in selected:
            yield from tasks.evidence(decision, embedder, data)

    if selected & {"fixed", "discovered"}:
        os.environ.setdefault("HF_HUB_OFFLINE", "1")
        from gliner2 import AutoExtractor

        config = DiscoveryConfig()
        model = AutoExtractor.from_pretrained(config.model, map_location="cpu")
        extractor = MetadataExtractor(model, config)
        if "fixed" in selected:
            yield from tasks.extraction(extractor, data=data)
        if "discovered" in selected:
            with GenerationClient.open(GenerationConfig(base_url=url)) as client:
                yield from tasks.extraction(
                    extractor, FieldDiscovery(client, config.seed), data=data
                )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tasks", choices=SUITES, nargs="+", default=SUITES)
    parser.add_argument("--output", type=Path, default=tasks.ROOT / "latest")
    parser.add_argument("--data", type=Path, default=tasks.DATA)
    parser.add_argument("--ollama", default="http://127.0.0.1:11434")
    args = parser.parse_args()
    cases = []
    for case in evaluate(set(args.tasks), args.ollama.rstrip("/"), args.data):
        print(case["task"], case["lang"], case["id"], flush=True)
        cases.append(case)
    save(
        args.output,
        cases,
        "Local benchmark using Crawlstr package functions. "
        "Model assignments are listed in the benchmark guide.",
    )
    print(args.output / "REPORT.md")


if __name__ == "__main__":
    main()
