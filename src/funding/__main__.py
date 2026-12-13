"""Funding entry points: questionnaire and app."""

import argparse
import json
import logging
import os
import subprocess
import sys
from dataclasses import replace
from pathlib import Path

from .config import DEFAULT_CONFIG, Config

logger = logging.getLogger(__name__)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, default=DEFAULT_CONFIG)
    commands = parser.add_subparsers(dest="command", required=True)
    questionnaire = commands.add_parser("questionnaire", help="Generate or publish a reviewed offline questionnaire")
    modes = questionnaire.add_mutually_exclusive_group()
    modes.add_argument("--out", type=Path, default=Path("questionnaire.json"), help="Draft output path")
    modes.add_argument("--publish", type=Path, help="Publish an explicitly reviewed draft")
    questionnaire.add_argument("--cache-dir", type=Path, default=Path(".questionnaire-cache"),
                               help="Offline generation response cache")
    commands.add_parser("app", help="Launch the Streamlit frontend")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
    if args.command == "app":
        subprocess.run([sys.executable, "-m", "streamlit", "run", str(Path(__file__).with_name("app.py"))],
                       env={**os.environ, "FUNDING_CONFIG": str(args.config.resolve())}, check=True)
        return

    from crawlstr.ai.embedding import EmbeddingModel
    from crawlstr.ai.generation import GenerationClient

    from .questionnaire import generate_questionnaire, reviewed_questions
    from .questionnaire_cache import CachedGeneration
    from .store import store_open

    config = Config.load(args.config)
    with store_open(config) as store:
        items = store.all_conditions()
        if args.publish:
            draft = json.loads(args.publish.read_text(encoding="utf-8"))
            questions = reviewed_questions(draft, items, config)
            store.save_questionnaire(items, questions)
            logger.info("Published %d reviewed questions.", len(questions))
            return
        generation = replace(config.crawlstr.generation, model=config.questionnaire_model,
                             context=config.questionnaire_context)
        with (
            EmbeddingModel.open(config.crawlstr.embedding) as embedder,
            GenerationClient.open(generation) as generator,
        ):
            draft = generate_questionnaire(items, embedder, CachedGeneration(generator, args.cache_dir), config)
    args.out.write_text(json.dumps(draft, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    logger.info("Wrote %d general and %d specific candidates to %s.",
                len(draft["general_questions"]), len(draft["specific_questions"]), args.out)
    logger.info("Review both question banks and their source links before publishing. Database unchanged.")


if __name__ == "__main__":
    main()
