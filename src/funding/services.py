"""Open existing crawlstr clients without starting a crawl or changing its schema."""

from contextlib import contextmanager
from os import getenv

from crawlstr.decision import DecisionClient
from crawlstr.records.embedding import EmbeddingModel

from .config import Settings
from .generation import Generator
from .store import FundingStore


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
