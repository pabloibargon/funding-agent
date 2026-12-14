"""Integration with real pgvector, isolated from the application's database."""

import psycopg
import pytest
from crawlstr.records.postgres import EmbeddedChunk, EmbeddedDocument, EmbeddedSection
from psycopg.rows import dict_row
from psycopg.types.json import Jsonb

from funding.qa import source_url


@pytest.fixture
def axes(config):
    dimensions = config.crawlstr.embedding.dimensions
    return [1.0, *([0.0] * (dimensions - 1))], [0.0, 1.0, *([0.0] * (dimensions - 2))]


@pytest.fixture
def catalogue(stores, opportunities, axes):
    x, _ = axes
    writer, reader = stores
    shared = EmbeddedDocument(
        "common",
        "https://grants.example/general.pdf",
        "pdf",
        [EmbeddedChunk("Terms for all calls", x, 1, 1)],
    )
    special = EmbeddedDocument(
        "special",
        "https://grants.example/export.pdf",
        "pdf",
        [EmbeddedChunk("Export costs up to €12,000.", x, 4, 4)],
        "Export annex",
    )
    ids = []
    for row, vector, documents in zip(
        opportunities[:2], axes, [[shared], [shared, special]], strict=True
    ):
        section = EmbeddedSection(
            "Requirements",
            2,
            "who",
            [EmbeddedChunk(row["metadata"][reader.field][0]["span"], vector)],
            [doc.digest for doc in documents],
        )
        rid = writer.write_record(
            "https://grants.example/",
            f"https://grants.example/{row['id']}",
            row["summary"],
            vector,
            [section],
            documents,
        )
        writer.connection.execute(
            "UPDATE records SET metadata = %s WHERE id = %s",
            (Jsonb(row["metadata"]), rid),
        )
        ids.append(rid)
    reader.connection.row_factory = dict_row
    return reader, ids


def test_summary_always_first_and_shared_annex_never_used(catalogue, axes):
    x, y = axes
    store, (first, second) = catalogue
    assert [r["id"] for r in store.search(y, 1)] == [second]
    hits = store.search_chunks(second, x, 10)
    assert [h["citation_id"].split(":")[0] for h in hits] == [
        "summary",
        "document",
        "html",
    ]
    assert source_url(hits[1]) == "https://grants.example/export.pdf#page=4"
    assert source_url(hits[2]) == "https://grants.example/35#who"
    assert store.search_chunks(second, x, 1) == hits[:1]
    other = store.search_chunks(first, x, 10)
    assert [h["citation_id"].split(":")[0] for h in other] == ["summary", "html"]
    assert store.search_chunks(-1, x, 10) == []


def test_questionnaire_replacement_is_atomic_and_coverage_counts_records(catalogue):
    store, ids = catalogue
    items = store.all_conditions()
    assert [item.record_id for item in items] == [ids[0], ids[0], ids[1]]
    specific = {
        "question": "Where do you operate?",
        "condition_ids": [items[1].id],
        "is_general": False,
    }
    general = {
        "question": "What does your business do?",
        "condition_ids": [i.id for i in items],
        "is_general": True,
    }
    store.save_questionnaire(items, [specific, general])
    bank = store.questionnaire()
    assert [(q["question"], q["coverage"]) for q in bank] == [
        (general["question"], 2),
        (specific["question"], 1),
    ]
    with pytest.raises(psycopg.errors.ForeignKeyViolation):
        store.save_questionnaire(items, [dict(general, condition_ids=["stale"])])
    assert store.questionnaire() == bank
    store.save_questionnaire(items, [])
    assert store.questionnaire() == []
