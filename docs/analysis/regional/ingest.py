"""Ingest a curated list of official detail pages using the Crawlstr pipeline."""

import argparse
import logging
import os
import time
from dataclasses import replace
from pathlib import Path
from types import SimpleNamespace
from urllib.parse import urlsplit

import httpx
import yaml
from bs4 import BeautifulSoup
from crawlstr.ai.chunking import Chunker
from crawlstr.ai.embedding import EmbeddingModel
from crawlstr.browser.aria import AriaItem
from crawlstr.browser.robots import USER_AGENT, Robots
from crawlstr.config import Config
from crawlstr.records.ingestion import RecordIngestion
from crawlstr.records.metadata import populate_metadata
from crawlstr.records.postgres import PostgresStore

HERE = Path(__file__).parent
SOURCES = {
    "eu": "https://www.spri.eus/laguntzak/",
    "ca": "https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/",
}


class OfficialPages:
    """Supply static main content and attached documents for known detail URLs."""

    def __init__(self, config, client):
        self.config = config
        self.client = client
        self.page = SimpleNamespace(url=config.agent.start_url)
        self.rules = Robots(30)
        self.last = 0

    def get(self, url):
        if urlsplit(url).netloc != urlsplit(self.page.url).netloc:
            raise ValueError(f"Unexpected origin: {url}")
        if reason := self.rules.denial_reason(url):
            raise ValueError(reason)
        time.sleep(
            max(
                0,
                self.config.browser.action_interval_seconds
                - (time.monotonic() - self.last),
            )
        )
        response = self.client.get(url)
        self.last = time.monotonic()
        response.raise_for_status()
        return response.content

    def fetch_document(self, url):
        data = self.get(url)
        if not data.startswith(b"%PDF"):
            raise ValueError(f"Unexpected document format: {url}")
        return data

    def fetch_html(self, url):
        if url != self.url:
            raise ValueError(url)
        return url, self.html

    def prepare(self, url, lang):
        self.url = url
        soup = BeautifulSoup(self.get(url), "html.parser", from_encoding="utf-8")
        content = soup.select_one("main" if lang == "ca" else ".layout-ayuda")
        title = soup.h1.get_text(" ", strip=True)
        for tag in reversed(content.select("form, nav, script, style")):
            tag.decompose()
        paragraphs = list(
            dict.fromkeys(
                " ".join(t.stripped_strings)
                for t in content.select("p")
                if len(t.text.strip()) > 85
            )
        )
        if not title or not paragraphs:
            raise ValueError(f"No summary: {url}")
        self.html = f"<main>{content}</main>"
        return [
            AriaItem("heading " + title),
            AriaItem("/url", url),
            *(AriaItem("text " + p) for p in paragraphs[:2]),
        ]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--refresh",
        action="append",
        default=[],
        help="Slug to re-ingest before enrichment",
    )
    parser.add_argument("stage", choices=["ingest", "metadata"])
    parser.add_argument("lang", choices=SOURCES)
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO)
    logging.getLogger("httpx").setLevel(logging.WARNING)
    source = SOURCES[args.lang]
    base = yaml.safe_load(
        (HERE.parents[2] / "funding-agent/src/funding/config.yml").read_text()
    )["crawlstr"]
    config = Config.from_mapping(base)
    config = replace(config, agent=replace(config.agent, start_url=source))
    dsn = os.getenv("CRAWLSTR_POSTGRES_DSN", config.postgres.dsn)
    urls = [
        url
        for url in (HERE / "urls.txt").read_text().splitlines()
        if urlsplit(url).netloc == urlsplit(source).netloc
    ]
    with (
        PostgresStore.open(dsn, config.embedding.dimensions) as store,
        EmbeddingModel.open(config.embedding) as model,
    ):
        present = {
            row[0]
            for row in store.connection.execute(
                "SELECT detail_page_url FROM records WHERE source_url=%s", (source,)
            )
        }
        if args.stage == "metadata":
            if present != set(urls):
                raise ValueError(
                    "Expected exactly the curated source before enrichment"
                )
            populate_metadata(store, config, model)
            return
        ingest = RecordIngestion(store, Chunker(config.chunking), model)
        with httpx.Client(timeout=60, headers={"User-Agent": USER_AGENT}) as client:
            browser = OfficialPages(config, client)
            for url in urls:
                if url not in present or url.rstrip("/").split("/")[-1] in args.refresh:
                    ingest(browser, browser.prepare(url, args.lang))


if __name__ == "__main__":
    main()
