"""Funding entry points: questionnaire and app."""

import argparse
import logging
import os
import subprocess
import sys
from pathlib import Path

from .config import DEFAULT_CONFIG, Config


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, default=DEFAULT_CONFIG)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("questionnaire", help="Generate and persist the offline questionnaire")
    commands.add_parser("app", help="Launch the Streamlit frontend")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
    if args.command == "app":
        subprocess.run([sys.executable, "-m", "streamlit", "run", str(Path(__file__).with_name("app.py"))],
                       env={**os.environ, "FUNDING_CONFIG": str(args.config.resolve())}, check=True)
        return

    from crawlstr.ai.embedding import EmbeddingModel
    from crawlstr.ai.generation import GenerationClient

    from .questionnaire import generate_questionnaire
    from .store import store_open

    config = Config.load(args.config)
    with (
        store_open(config) as store,
        EmbeddingModel.open(config.crawlstr.embedding) as embedder,
        GenerationClient.open(config.crawlstr.generation) as generator,
    ):
        items = store.all_conditions()
        questions = generate_questionnaire(items, embedder, generator, config)
        store.save_questionnaire(items, questions)
    print(f"Saved {len(questions)} questions.")


if __name__ == "__main__":
    main()
