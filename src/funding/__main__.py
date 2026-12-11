"""Funding entry points: questionnaire, match, qa, app."""

import argparse
import json
import logging
import os
import subprocess
import sys
from pathlib import Path

from .config import DEFAULT_CONFIG, Settings


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, default=DEFAULT_CONFIG)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("questionnaire", help="Generate and persist the offline questionnaire")
    match = commands.add_parser("match", help="Retrieve and assess funding opportunities")
    match.add_argument("--description")
    match.add_argument("--answers", type=Path, help="JSON object of question IDs to free-text answers")
    match.add_argument("--no-refine", action="store_true", help="Skip optional follow-up questions")
    qa = commands.add_parser("qa", help="Ask a grounded question about one record")
    qa.add_argument("record_id", type=int)
    qa.add_argument("question")
    commands.add_parser("app", help="Launch the Streamlit frontend")
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
    settings = Settings.load(args.config)
    if args.command == "app":
        subprocess.run([sys.executable, "-m", "streamlit", "run", str(Path(__file__).with_name("app.py"))],
                       env={**os.environ, "FUNDING_CONFIG": str(args.config.resolve())}, check=True)
        return

    from crawlstr.ai.embedding import EmbeddingModel

    from .generation import Generator
    from .store import search_services, store_open

    if args.command == "questionnaire":
        from .questionnaire import generate_questionnaire

        with (store_open(settings) as store,
              EmbeddingModel.open(settings.crawlstr.embedding) as embedder,
              Generator.open(settings) as generator):
            items, count = store.all_conditions()
            artifact = generate_questionnaire(items, count, embedder, generator, settings)
            store.save_questionnaire(artifact)
        print(json.dumps({"records": count, "conditions": len(items), "clusters": len(artifact["clusters"]),
                          "questions": artifact["questions"], "not_askable": len(artifact["not_askable"]),
                          "unmapped": len(artifact["unmapped"])}, ensure_ascii=False, indent=2))
    elif args.command == "qa":
        from .qa import answer

        with search_services(settings) as (store, embedder, decision), Generator.open(settings) as generator:
            print(json.dumps(answer(store, embedder, generator, decision, settings, args.record_id, args.question), ensure_ascii=False, indent=2))
    else:
        from .matching import evaluate, recommendations, refine, retrieve
        from .questionnaire import (
            followup_questions,
            general_questions,
            profile_answers,
        )

        with search_services(settings) as (store, embedder, decision):
            questionnaire = store.questionnaire()
            description = args.description if args.description is not None else input("Describe your organization, work and funding interests:\n")
            if not description.strip():
                parser.error("A nonempty organization description is needed for semantic retrieval")
            answers = json.loads(args.answers.read_text()) if args.answers else {}
            if not args.answers:
                for q in general_questions(questionnaire, settings):
                    answers[q["id"]] = input(q["question"] + " (Enter to skip)\n")
            profile = {"description": description, "answers": profile_answers(questionnaire, answers)}
            results = evaluate(retrieve(store, embedder, description, settings.top_k), profile, decision, settings)
            if not args.no_refine and not args.answers:
                questions = followup_questions(questionnaire, results, set(answers), settings.followup_questions)
                for q in questions:
                    answers[q["id"]] = input(q["question"] + " (Enter to skip)\n")
                answered = [q for q in questions if answers[q["id"]].strip()]
                if answered:
                    profile["answers"] = profile_answers(questionnaire, answers)
                    results = refine(results, answered, profile, decision, settings)
            print(json.dumps(recommendations(results), ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
