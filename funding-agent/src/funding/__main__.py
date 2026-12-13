"""Funding entry points: questionnaire and app."""

import argparse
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
    commands.add_parser("questionnaire", help="Generate and store the questionnaire")
    commands.add_parser("app", help="Launch the Streamlit frontend")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
    if args.command == "app":
        subprocess.run([sys.executable, "-m", "streamlit", "run", str(Path(__file__).with_name("app.py"))],
                       env={**os.environ, "FUNDING_CONFIG": str(args.config.resolve())}, check=True)
        return

    from crawlstr.ai.decision import DecisionClient
    from crawlstr.ai.embedding import EmbeddingModel
    from crawlstr.ai.generation import GenerationClient

    from .questionnaire import generate_questionnaire, reviewed_questions
    from .store import store_open

    config = Config.load(args.config)
    with store_open(config) as store:
        items = store.all_conditions()
        generation = replace(config.crawlstr.generation, model=config.questionnaire_model,
                             context=config.questionnaire_context)
        with (
            EmbeddingModel.open(config.crawlstr.embedding) as embedder,
            GenerationClient.open(generation) as generator,
            DecisionClient.open(config.crawlstr.model) as decision,
        ):
            draft = generate_questionnaire(items, embedder, generator, config, decision,
                                           store.record_summaries())
        questions = reviewed_questions(draft, store.all_conditions(), config)
        store.save_questionnaire(items, questions)
        logger.info("Stored %d questions in the database.", len(questions))


if __name__ == "__main__":
    main()
