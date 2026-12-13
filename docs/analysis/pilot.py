"""Diagnóstico con modelos locales y entradas sintéticas. Ejecutar desde funding-agent."""

import json
from unittest.mock import Mock

from crawlstr.ai.decision import DecisionClient
from crawlstr.ai.generation import GenerationClient
from funding.config import Config
from funding.eligibility import assess, conditions
from funding.qa import answer

SCENARIOS = [
    (
        "Solo pueden solicitar la ayuda las cooperativas.",
        [
            "Somos una cooperativa.",
            "Somos una asociación, no una cooperativa.",
            "Trabajamos en robótica.",
        ],
        "La oficina abre a las nueve.",
    ),
    (
        "El proyecto debe durar como máximo 12 meses.",
        [
            "El proyecto dura 12 meses.",
            "El proyecto dura 15 meses.",
            "El proyecto estudia la movilidad.",
        ],
        "Las solicitudes se presentan por internet.",
    ),
    (
        "Only universities may apply.",
        [
            "We are a university.",
            "We are a private company, not a university.",
            "We develop sensors.",
        ],
        "The help desk opens at nine.",
    ),
    (
        "The project must last at most 12 months.",
        [
            "Our project lasts 12 months.",
            "Our project lasts 15 months.",
            "Our project studies mobility.",
        ],
        "Applications are submitted online.",
    ),
]
CASES = [
    ("El plazo termina el 6 de mayo.", "¿Cuándo termina el plazo?", "6 de mayo"),
    (
        "Solo pueden solicitar la ayuda las cooperativas.",
        "¿Quién puede solicitar la ayuda?",
        "cooperativas",
    ),
    ("El plazo termina el 6 de mayo.", "¿Cuál es el presupuesto total?", None),
    (
        "La ayuda cubre el 30 % del transporte.",
        "¿Qué porcentaje cubre para equipos?",
        None,
    ),
    ("Applications close on 6 May.", "When is the deadline?", "6 May"),
    ("Only universities may apply.", "Who may apply?", "universities"),
    ("Applications close on 6 May.", "What is the total budget?", None),
    (
        "The grant covers 30% of transport costs.",
        "What percentage of equipment costs is covered?",
        None,
    ),
]


def emit(**row):
    print(json.dumps(row, ensure_ascii=False), flush=True)


def run():
    config = Config.load()
    with DecisionClient.open(config.crawlstr.model) as client:
        for i, (rule, profiles, other) in enumerate(SCENARIOS, 1):
            targets = ["satisfied", "not_satisfied", "undetermined", "not_applicable"]
            for j, (profile, expected) in enumerate(
                zip(profiles + profiles[:1], targets, strict=True)
            ):
                statement = other if j == 3 else rule
                data = [
                    {"span": statement, "source": {"kind": "summary"}, "covered": []}
                ]
                group = conditions(
                    {"id": i, "metadata": {config.eligibility_field: data}},
                    config.eligibility_field,
                )
                check = assess(
                    group[0],
                    group,
                    {"description": profile, "answers": {}},
                    client,
                    config.decision_threshold,
                )
                emit(
                    task="eligibility",
                    scenario=i,
                    statement=statement,
                    profile=profile,
                    expected=expected,
                    probabilities=check["probabilities"],
                    actual=check["status"],
                )
        # Se inyecta un único pasaje. Se aísla así la generación de la recuperación.
        store, embedder = Mock(), Mock()
        embedder.embed.return_value = [[1.0]]
        with GenerationClient.open(config.crawlstr.generation) as generator:
            recorder = Mock(wraps=generator)
            for i, (text, question, target) in enumerate(CASES, 1):
                store.search_chunks.return_value = [
                    {
                        "citation_id": "summary",
                        "text": text,
                        "url": "https://example.org/",
                        "page_start": None,
                        "heading": None,
                        "anchor": None,
                    }
                ]
                intermediate = []

                def generate(*args, intermediate=intermediate, **kwargs):
                    intermediate.append(generator.generate(*args, **kwargs))
                    return intermediate[-1]

                recorder.generate.side_effect = generate
                result = answer(store, embedder, recorder, client, config, i, question)
                emit(
                    task="qa",
                    case=i,
                    source=text,
                    question=question,
                    expected=target,
                    generated=intermediate[0],
                    verified=result,
                )


if __name__ == "__main__":
    run()
