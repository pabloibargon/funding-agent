"""Local Ollama contract tests with real application clients and profiles."""

import httpx
import pytest
from crawlstr.ai.decision import DecisionClient
from crawlstr.ai.embedding import EmbeddingModel
from crawlstr.ai.generation import GenerationClient

from funding.matching import evaluate
from funding.qa import GeneratedAnswer, OpportunityQA


def require_model(base, model):
    try:
        response = httpx.get(
            base.removesuffix("/v1").rstrip("/") + "/api/tags", timeout=5
        )
    except httpx.ConnectError as exc:
        pytest.skip(f"Ollama unavailable: {exc}")
    if response.status_code in {404, 502, 503, 504}:
        pytest.skip(f"Ollama unavailable at {base}")
    response.raise_for_status()
    names = {m["name"].removesuffix(":latest") for m in response.json()["models"]}
    if model.removesuffix(":latest") not in names:
        pytest.skip(f"Model {model} is not installed")


@pytest.fixture(scope="module")
def decisions(config):
    settings = config.crawlstr.model
    require_model(settings.base_url, settings.model)
    with DecisionClient.open(settings) as client:
        yield client


def test_real_decisions_are_associated_with_the_correct_record(
    config, opportunities, rules, decisions
):
    results = evaluate(
        opportunities,
        {"description": "We are an SME with a facility in Barcelona, Catalonia."},
        decisions,
        config,
    )
    by_id = {r["id"]: r for r in results}
    assert [c["id"] for c in by_id[31]["conditions"]] == [c.id for c in rules[:2]]
    assert [c["id"] for c in by_id[35]["conditions"]] == [rules[2].id]
    assert by_id[39]["status"] == "uncertain"
    assert all(0 <= r["score"] <= 1 for r in results)
    assert results == sorted(results, key=lambda r: (-r["score"], r["id"]))


def test_real_qa_quotes_only_the_selected_opportunity(config, decisions, stores):
    from psycopg.rows import dict_row

    embedding = config.crawlstr.embedding
    generation = config.crawlstr.generation
    require_model(embedding.base_url, embedding.model)
    require_model(generation.base_url, generation.model)
    # Use a second, known distractor which gives a different answer to the same question.
    summaries = [
        "The Forest Restoration Grant closes on 15 May 2027.",
        "The Marine Research Grant closes on 22 June 2027.",
    ]
    writer, store = stores
    with (
        EmbeddingModel.open(embedding) as embedder,
        GenerationClient.open(generation) as generator,
    ):
        ids = [
            writer.write_record(
                "https://grants.example/",
                f"https://grants.example/{i}",
                text,
                vector,
                [],
                [],
            )
            for i, (text, vector) in enumerate(
                zip(summaries, embedder.embed(summaries), strict=True)
            )
        ]
        store.connection.row_factory = dict_row
        qa = OpportunityQA(store, embedder, generator, decisions, config, ids[0])
        answer = qa.answer("When does the Forest Restoration Grant close?")
        assert answer.claims
        for claim in answer.claims:
            assert claim["quote"] in summaries[0]
            assert claim["url"] == "https://grants.example/0"
        unknown = OpportunityQA(store, embedder, generator, decisions, config, -1)
        empty = unknown.answer("When does the Forest Restoration Grant close?")
        assert empty.claims == [] and not empty.complete
        # A faulty citation is rejected even when the response claims completeness.
        generated = GeneratedAnswer.model_validate(
            {
                "complete": True,
                "claims": [
                    {
                        "claim": "The deadline is June.",
                        "quote": summaries[1],
                        "citation_id": "summary",
                    },
                    {
                        "claim": "The grant closes in May.",
                        "quote": summaries[0],
                        "citation_id": "unknown",
                    },
                ],
            }
        )
        sources = store.search_chunks(ids[0], embedder.embed(["deadline"])[0], 3)
        rejected = qa._verify("When?", summaries[0], sources, generated)
        assert not rejected.complete and not rejected.claims
        # Preserve a supported claim, but flag the mixed answer as incomplete.
        from funding.qa import GeneratedClaim

        valid = answer.claims[0]
        generated.claims.append(
            GeneratedClaim(
                claim=valid["claim"], quote=valid["quote"], citation_id="summary"
            )
        )
        partial = qa._verify(
            "When does the Forest Restoration Grant close?",
            summaries[0],
            sources,
            generated,
        )
        assert not partial.complete and partial.claims == [valid]
