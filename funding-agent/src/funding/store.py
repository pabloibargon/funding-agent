"""Read crawlstr tables; persist only funding-owned derived data."""

import json
from contextlib import contextmanager
from os import getenv
from pathlib import Path
from typing import TypedDict

import psycopg
from crawlstr.ai.decision import DecisionClient
from crawlstr.ai.embedding import EmbeddingModel
from psycopg.rows import DictRow, dict_row

from .config import Config
from .eligibility import conditions


class SourceChunk(TypedDict):
    citation_id: str
    text: str
    url: str
    heading: str | None
    anchor: str | None
    page_start: int | None


class FundingStore:
    def __init__(self, connection, field: str):
        self.connection = connection
        self.field = field

    @classmethod
    @contextmanager
    def open(cls, dsn: str, field: str):
        with psycopg.Connection[DictRow].connect(
            dsn, autocommit=True, row_factory=dict_row
        ) as connection:
            yield cls(connection, field)

    def all_conditions(self):
        rows = self.connection.execute(
            "SELECT id, metadata FROM records ORDER BY id"
        ).fetchall()
        return [c for row in rows for c in conditions(row, self.field)]

    def save_questionnaire(self, items, questions: list[dict]) -> None:
        # Replacement is atomic: readers see either the old or the new artifact.
        with self.connection.transaction():
            self.connection.execute(Path(__file__).with_name("schema.sql").read_text())
            self.connection.execute("DELETE FROM funding.question")
            self.connection.execute("DELETE FROM funding.condition")
            for condition in items:
                self.connection.execute(
                    "INSERT INTO funding.condition (id, record_id) VALUES (%s, %s)",
                    (condition.id, condition.record_id),
                )
            for question in questions:
                row = self.connection.execute(
                    "INSERT INTO funding.question (text, is_general) VALUES (%s, %s) RETURNING id",
                    (question["question"], question["is_general"]),
                ).fetchone()
                for cid in question["condition_ids"]:
                    self.connection.execute(
                        "INSERT INTO funding.question_condition VALUES (%s, %s)",
                        (row["id"], cid),
                    )

    def questionnaire(self) -> list[dict]:
        return self.connection.execute(
            """SELECT q.id, q.text AS question, q.is_general, COUNT(DISTINCT c.record_id) AS coverage,
                      COALESCE(array_agg(qc.condition_id ORDER BY qc.condition_id)
                          FILTER (WHERE qc.condition_id IS NOT NULL), ARRAY[]::text[]) AS condition_ids
               FROM funding.question q
               LEFT JOIN funding.question_condition qc ON qc.question_id = q.id
               LEFT JOIN funding.condition c ON c.id = qc.condition_id
               GROUP BY q.id ORDER BY q.is_general DESC,
                   CASE WHEN q.is_general THEN q.id END, coverage DESC, lower(q.text), q.id"""
        ).fetchall()

    def search(self, embedding: list[float], limit: int) -> list[dict]:
        return self.connection.execute(
            """
            SELECT id, source_url, detail_page_url, summary, metadata,
                   summary_embedding <=> %s::vector AS distance
            FROM records ORDER BY distance, id LIMIT %s
            """,
            (json.dumps(embedding), limit),
        ).fetchall()

    def search_chunks(
        self, record_id: int, embedding: list[float], limit: int
    ) -> list[SourceChunk]:
        # A link to a shared document does not establish which passages apply.
        # Keep the selected summary as context even when its similarity is low.
        return self.connection.execute(
            """
            WITH sources AS (
                SELECT 'summary' AS citation_id, r.summary AS text,
                    COALESCE(r.detail_page_url, r.source_url) AS url,
                    NULL::text AS heading, NULL::text AS anchor,
                    NULL::integer AS page_start,
                    r.summary_embedding AS embedding
                FROM records r WHERE r.id = %(id)s
                UNION ALL
                SELECT 'html:' || s.id || ':' || c.id, c.text,
                    COALESCE(r.detail_page_url, r.source_url), s.heading, s.anchor,
                    NULL::integer, c.embedding
                FROM detail_sections s
                JOIN records r ON r.id = s.record_id
                JOIN section_chunk sc ON sc.section_id = s.id
                JOIN content_chunk c ON c.id = sc.chunk_id
                WHERE s.record_id = %(id)s
                UNION ALL
                SELECT 'document:' || d.id || ':' || dc.ordinal, c.text,
                    d.url, d.title, NULL::text, dc.page_start, c.embedding
                FROM (SELECT DISTINCT sd.document_id FROM detail_sections s
                      JOIN section_document sd ON sd.section_id = s.id
                      WHERE s.record_id = %(id)s) linked
                JOIN documents d ON d.id = linked.document_id
                JOIN document_chunk dc ON dc.document_id = d.id
                JOIN content_chunk c ON c.id = dc.chunk_id
                WHERE NOT EXISTS (
                    SELECT 1 FROM section_document sd
                    JOIN detail_sections s ON s.id = sd.section_id
                    WHERE sd.document_id = d.id AND s.record_id <> %(id)s
                )
            )
            SELECT citation_id, text, url, heading, anchor, page_start
            FROM sources ORDER BY (citation_id <> 'summary'),
                embedding <=> %(embedding)s::vector, citation_id LIMIT %(limit)s
            """,
            {"id": record_id, "embedding": json.dumps(embedding), "limit": limit},
        ).fetchall()


@contextmanager
def store_open(config: Config):
    dsn = getenv("CRAWLSTR_POSTGRES_DSN") or config.crawlstr.postgres.dsn
    with FundingStore.open(dsn, config.eligibility_field) as store:
        yield store


@contextmanager
def search_services(config: Config):
    with (
        store_open(config) as store,
        EmbeddingModel.open(config.crawlstr.embedding) as embedder,
        DecisionClient.open(config.crawlstr.model) as decision,
    ):
        yield store, embedder, decision
