"""Read crawlstr tables; persist only funding-owned derived data."""

import json
from contextlib import contextmanager
from os import getenv
from pathlib import Path

import psycopg
from crawlstr.ai.decision import DecisionClient
from crawlstr.ai.embedding import EmbeddingModel
from psycopg.rows import dict_row

from .config import Settings
from .eligibility import conditions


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
        # Replacement is atomic: readers see either the old or the new artifact.
        with self.connection.transaction():
            self.connection.execute(Path(__file__).with_name("schema.sql").read_text())
            self.connection.execute("DELETE FROM funding.question")
            self.connection.execute("DELETE FROM funding.cluster")
            self.connection.execute("DELETE FROM funding.condition")
            self.connection.execute(
                """INSERT INTO funding.questionnaire_version (id, field, record_count)
                   VALUES (1, %s, %s) ON CONFLICT (id) DO UPDATE
                   SET field = EXCLUDED.field, record_count = EXCLUDED.record_count, generated_at = now()""",
                (self.field, payload["record_count"]),
            )
            excluded, unmapped = set(payload["not_askable"]), set(payload["unmapped"])
            for cid, condition in payload["conditions"].items():
                disposition = "not_askable" if cid in excluded else "unmapped" if cid in unmapped else "covered"
                self.connection.execute(
                    "INSERT INTO funding.condition (id, record_id, text, disposition) VALUES (%s, %s, %s, %s)",
                    (cid, condition["record_id"], condition["text"], disposition),
                )
            for cluster in payload["clusters"]:
                self.connection.execute("INSERT INTO funding.cluster (id) VALUES (%s)", (cluster["id"],))
                for cid in cluster["condition_ids"]:
                    self.connection.execute("INSERT INTO funding.cluster_condition VALUES (%s, %s)", (cluster["id"], cid))
            for question in payload["questions"]:
                row = self.connection.execute(
                    "INSERT INTO funding.question (text, coverage) VALUES (%s, %s) RETURNING id",
                    (question["question"], question["coverage"]),
                ).fetchone()
                question["id"] = f"q_{row['id']}"
                for cid in question["condition_ids"]:
                    self.connection.execute("INSERT INTO funding.question_condition VALUES (%s, %s)", (row["id"], cid))

    def questionnaire(self) -> dict:
        if self.connection.execute("SELECT to_regclass('funding.questionnaire_version') AS name").fetchone()["name"] is None:
            raise RuntimeError("Run `python -m funding questionnaire` first")
        # A repeatable snapshot keeps all relational reads on the same version.
        with self.connection.transaction():
            self.connection.execute("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ")
            version = self.connection.execute(
                "SELECT record_count FROM funding.questionnaire_version WHERE id = 1 AND field = %s", (self.field,)
            ).fetchone()
            if version is None:
                raise RuntimeError("Run `python -m funding questionnaire` for the configured field first")
            conditions = self.connection.execute("SELECT * FROM funding.condition ORDER BY id").fetchall()
            clusters = self.connection.execute("SELECT cluster_id, condition_id FROM funding.cluster_condition ORDER BY cluster_id, condition_id").fetchall()
            questions = self.connection.execute("SELECT * FROM funding.question ORDER BY coverage DESC, lower(text), id").fetchall()
            links = self.connection.execute("SELECT question_id, condition_id FROM funding.question_condition ORDER BY question_id, condition_id").fetchall()
            by_id = {c["id"]: {"record_id": c["record_id"], "text": c["text"]} for c in conditions}
            cluster_map = {}
            for link in clusters:
                cluster_map.setdefault(link["cluster_id"], []).append(link["condition_id"])
            question_map = {}
            for link in links:
                question_map.setdefault(link["question_id"], []).append(link["condition_id"])
            return {
                "record_count": version["record_count"], "conditions": by_id,
                "clusters": [{"id": k, "condition_ids": v} for k, v in cluster_map.items()],
                "questions": [{"id": f"q_{q['id']}", "question": q["text"], "coverage": q["coverage"],
                               "condition_ids": question_map.get(q["id"], []),
                               "record_ids": sorted({by_id[cid]["record_id"] for cid in question_map.get(q["id"], [])})}
                              for q in questions],
                "not_askable": [c["id"] for c in conditions if c["disposition"] == "not_askable"],
                "unmapped": [c["id"] for c in conditions if c["disposition"] == "unmapped"],
            }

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


@contextmanager
def store_open(settings: Settings):
    dsn = getenv("CRAWLSTR_POSTGRES_DSN") or settings.crawlstr.postgres.dsn
    with FundingStore.open(dsn, settings.eligibility_field) as store:
        yield store


@contextmanager
def search_services(settings: Settings):
    with (
        store_open(settings) as store,
        EmbeddingModel.open(settings.crawlstr.embedding) as embedder,
        DecisionClient.open(settings.crawlstr.model) as decision,
    ):
        yield store, embedder, decision
