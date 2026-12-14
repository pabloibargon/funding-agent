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
    parser.add_argument(
        "--verbose", action="store_true", help="Log individual questionnaire decisions"
    )
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("questionnaire", help="Generate and store the questionnaire")
    commands.add_parser("app", help="Launch the Streamlit frontend")
    args = parser.parse_args()
    logging.basicConfig(
        level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s"
    )
    if args.verbose:
        logging.getLogger("funding.questionnaire").setLevel(logging.DEBUG)
    if args.command == "app":
        subprocess.run(
            [
                sys.executable,
                "-m",
                "streamlit",
                "run",
                str(Path(__file__).with_name("app.py")),
            ],
            env={**os.environ, "FUNDING_CONFIG": str(args.config.resolve())},
            check=True,
        )
        return

    from crawlstr.ai.embedding import EmbeddingModel
    from crawlstr.ai.generation import GenerationClient

    from .questionnaire import generate_questionnaire
    from .store import store_open

    config = Config.load(args.config)
    with store_open(config) as store:
        items = store.all_conditions()
        if not items:
            raise RuntimeError(
                "No extracted eligibility conditions; existing questionnaire unchanged"
            )
        logger.info("Generating questionnaire from %d conditions", len(items))
        generation = replace(
            config.crawlstr.generation,
            model=config.questionnaire_model,
            context=config.questionnaire_context,
        )
        with (
            EmbeddingModel.open(config.crawlstr.embedding) as embedder,
            GenerationClient.open(generation) as generator,
        ):
            questions = generate_questionnaire(items, embedder, generator, config)
        if {c.id for c in items} != {c.id for c in store.all_conditions()}:
            raise RuntimeError(
                "Eligibility conditions changed during generation; existing questionnaire unchanged"
            )
        if not questions:
            logger.warning("No usable questions found; storing an empty questionnaire")
        store.save_questionnaire(items, questions)
        logger.info("Stored %d questions in the database.", len(questions))


if __name__ == "__main__":
    main()
