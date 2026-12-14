import json
from pathlib import Path

import pytest

from funding.config import Config
from funding.eligibility import conditions

FIXTURES = Path(__file__).parent / "fixtures"


@pytest.fixture(scope="session")
def config():
    return Config.load()


@pytest.fixture
def opportunities():
    return json.loads((FIXTURES / "opportunities.json").read_text())


@pytest.fixture
def rules(config, opportunities):
    return [
        c for row in opportunities for c in conditions(row, config.eligibility_field)
    ]


@pytest.fixture
def distributions():
    return json.loads((FIXTURES / "decisions.json").read_text())


@pytest.fixture(scope="session")
def test_database(config):
    """The funding schema uses qualified names, so give it a disposable database."""
    import os
    from uuid import uuid4

    import psycopg
    from psycopg import sql
    from psycopg.conninfo import make_conninfo

    admin = os.getenv("FUNDING_TEST_DSN", config.crawlstr.postgres.dsn)
    try:
        connection = psycopg.connect(admin, autocommit=True, connect_timeout=3)
    except psycopg.OperationalError as exc:
        pytest.skip(f"PostgreSQL unavailable: {exc}")
    with connection:
        if not connection.execute(
            "SELECT 1 FROM pg_available_extensions WHERE name = 'vector'"
        ).fetchone():
            pytest.skip("pgvector unavailable")
        name = "funding_test_" + uuid4().hex
        try:
            connection.execute(
                sql.SQL("CREATE DATABASE {}").format(sql.Identifier(name))
            )
        except psycopg.errors.InsufficientPrivilege:
            pytest.skip("The test role cannot create an isolated database")
        try:
            yield make_conninfo(admin, dbname=name)
        finally:
            connection.execute(sql.SQL("DROP DATABASE {}").format(sql.Identifier(name)))


@pytest.fixture
def stores(test_database, config):
    from crawlstr.records.postgres import PostgresStore

    from funding.store import FundingStore

    with PostgresStore.open(
        test_database, config.crawlstr.embedding.dimensions
    ) as writer:
        db = writer.connection
        with db.transaction(force_rollback=True):
            reader = FundingStore(db, config.eligibility_field)
            yield writer, reader
