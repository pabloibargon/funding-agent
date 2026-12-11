"""Read crawlstr tables; persist only funding-owned derived data."""

import json
from contextlib import contextmanager
from pathlib import Path

import psycopg
from psycopg.rows import dict_row
from psycopg.types.json import Jsonb

from .conditions import conditions


class FundingStore:
    def __init__(self, connection, field: str):
        self.connection = connection
        self.field = field

    @classmethod
    @contextmanager
    def open(cls, dsn: str, field: str):
        # Do not call PostgresStore.open(): that initializes/migrates generic tables.
        with psycopg.connect(dsn, autocommit=True, row_factory=dict_row) as connection:
            yield cls(connection, field)

    def all_conditions(self):
        rows = self.connection.execute("SELECT id, metadata FROM records ORDER BY id").fetchall()
        return [c for row in rows for c in conditions(row, self.field)], len(rows)

    def save_questionnaire(self, payload: dict) -> None:
        with self.connection.transaction():
            self.connection.execute(Path(__file__).with_name("schema.sql").read_text())
            self.connection.execute(
                """
                INSERT INTO funding.questionnaire (id, field, payload) VALUES (1, %s, %s)
                ON CONFLICT (id) DO UPDATE SET field = EXCLUDED.field,
                    payload = EXCLUDED.payload, generated_at = now()
                """,
                (self.field, Jsonb(payload)),
            )

    def questionnaire(self) -> dict:
        # A missing table/row must not silently behave like a valid empty questionnaire.
        if self.connection.execute("SELECT to_regclass('funding.questionnaire') AS name").fetchone()["name"] is None:
            raise RuntimeError("Run `python -m funding questionnaire` first")
        row = self.connection.execute(
            "SELECT payload FROM funding.questionnaire WHERE id = 1 AND field = %s",
            (self.field,),
        ).fetchone()
        if row is None:
            raise RuntimeError("Run `python -m funding questionnaire` for the configured field first")
        return row["payload"]

    def search(self, embedding: list[float], limit: int) -> list[dict]:
        return self.connection.execute(
            """
            SELECT id, source_url, detail_page_url, summary, metadata,
                   summary_embedding <=> %s::vector AS distance
            FROM records ORDER BY distance, id LIMIT %s
            """,
            (json.dumps(embedding), limit),
        ).fetchall()

    def search_chunks(self, record_id: int, embedding: list[float], limit: int) -> list[dict]:
        # Only the selected record's summary, HTML chunks and linked documents.
        # Deduplicate linked document IDs before reading their chunks.
        return self.connection.execute(
            """
            WITH sources AS (
                SELECT 'summary' AS citation_id, r.summary AS text,
                    r.source_url AS url,
                    NULL::text AS heading, NULL::text AS anchor,
                    NULL::integer AS page_start, NULL::integer AS page_end,
                    r.summary_embedding AS embedding
                FROM records r WHERE r.id = %(id)s
                UNION ALL
                SELECT 'html:' || s.id || ':' || c.id, c.text,
                    COALESCE(r.detail_page_url, r.source_url), s.heading, s.anchor,
                    NULL::integer, NULL::integer, c.embedding
                FROM detail_sections s
                JOIN records r ON r.id = s.record_id
                JOIN section_chunk sc ON sc.section_id = s.id
                JOIN content_chunk c ON c.id = sc.chunk_id
                WHERE s.record_id = %(id)s
                UNION ALL
                SELECT 'document:' || d.id || ':' || dc.ordinal, c.text,
                    d.url, d.title, NULL::text, dc.page_start, dc.page_end, c.embedding
                FROM (SELECT DISTINCT sd.document_id FROM detail_sections s
                      JOIN section_document sd ON sd.section_id = s.id
                      WHERE s.record_id = %(id)s) linked
                JOIN documents d ON d.id = linked.document_id
                JOIN document_chunk dc ON dc.document_id = d.id
                JOIN content_chunk c ON c.id = dc.chunk_id
            )
            SELECT citation_id, text, url, heading, anchor, page_start, page_end,
                   embedding <=> %(embedding)s::vector AS distance
            FROM sources ORDER BY distance, citation_id LIMIT %(limit)s
            """,
            {"id": record_id, "embedding": json.dumps(embedding), "limit": limit},
        ).fetchall()
