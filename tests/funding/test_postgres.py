"""Opt-in SQL integration test. Use a disposable pgvector database."""

import os

import pytest


def test_funding_store_on_postgres():
    dsn = os.getenv("FUNDING_TEST_DSN")
    if not dsn:
        pytest.skip("Set FUNDING_TEST_DSN to a disposable PostgreSQL/pgvector database")
    psycopg = pytest.importorskip("psycopg")
    from psycopg.rows import dict_row
    from psycopg.types.json import Jsonb
    from funding.store import FundingStore

    with psycopg.connect(dsn, autocommit=True, row_factory=dict_row) as connection:
        with connection.transaction(force_rollback=True):
            connection.execute("CREATE EXTENSION IF NOT EXISTS vector")
            # Temp tables shadow the generic tables. All writes, including the
            # funding questionnaire, roll back at the end of this test.
            connection.execute("""
                CREATE TEMP TABLE records (id bigint PRIMARY KEY, source_url text,
                    detail_page_url text, summary text, summary_embedding vector(2), metadata jsonb);
                CREATE TEMP TABLE detail_sections (id bigint, record_id bigint, heading text, anchor text);
                CREATE TEMP TABLE content_chunk (id bigint, text text, embedding vector(2));
                CREATE TEMP TABLE section_chunk (section_id bigint, chunk_id bigint);
                CREATE TEMP TABLE section_document (section_id bigint, document_id bigint);
                CREATE TEMP TABLE documents (id bigint, url text, title text);
                CREATE TEMP TABLE document_chunk (document_id bigint, chunk_id bigint,
                    ordinal int, page_start int, page_end int);
            """)
            connection.execute("INSERT INTO records VALUES (1, 'https://example.org/calls', 'https://example.org/1', 'Call 1', '[1,0]', %s), (2, 'https://example.org/calls', 'https://example.org/2', 'Call 2', '[0,1]', NULL)",
                               (Jsonb({"Eligibility criteria": [{"span": "Spain only", "source": {"kind": "summary"}}]}),))
            connection.execute("""
                INSERT INTO detail_sections VALUES (10, 1, 'Eligibility', 'eligibility'),
                    (11, 1, 'Other', NULL), (20, 2, 'Eligibility', 'eligibility');
                INSERT INTO content_chunk VALUES (100, 'Spain only', '[1,0]'),
                    (101, 'Document requirements', '[1,0]'), (200, 'Wrong record', '[1,0]');
                INSERT INTO section_chunk VALUES (10, 100), (20, 200);
                INSERT INTO documents VALUES (30, 'https://example.org/rules.pdf', 'Rules');
                INSERT INTO section_document VALUES (10, 30), (11, 30);
                INSERT INTO document_chunk VALUES (30, 101, 0, 3, 3);
            """)
            store = FundingStore(connection, "Eligibility criteria")
            items, count = store.all_conditions()
            assert count == 2 and len(items) == 1 and items[0].record_id == 1
            payload = {"questions": [], "clusters": [], "conditions": {}}
            store.save_questionnaire(payload)
            assert store.questionnaire() == payload
            assert [r["id"] for r in store.search([1, 0], 2)] == [1, 2]
            sources = store.search_chunks(1, [1, 0], 10)
            assert {s["citation_id"] for s in sources} == {"summary", "html:10:100", "document:30:0"}
            assert len(sources) == 3
            assert next(s for s in sources if s["citation_id"] == "document:30:0")["page_start"] == 3
            assert all(s["text"] != "Wrong record" for s in sources)
