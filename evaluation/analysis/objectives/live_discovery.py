"""Measure live collection discovery in a fresh Crawlstr browser session."""

import argparse
import json
from datetime import UTC, datetime
from urllib.parse import urljoin

import httpx
from crawlstr.agents.cookies import CookieAgent
from crawlstr.agents.navigation import NavigationBudgetExhausted
from crawlstr.agents.records import RecordDiscoveryAgent
from crawlstr.ai.decision import DecisionClient
from crawlstr.browser import AgentBrowser
from crawlstr.browser.actions.action import ActionException
from crawlstr.browser.collection import iter_record_rows
from crawlstr.config import AgentConfig, BrowserConfig, Config, ModelConfig
from crawlstr.records.pages import detail_url
from playwright.sync_api import Error as BrowserError

# The reference selectors read the published card links. The agent never sees them.
PORTALS = {
    "ukri": (
        "https://www.ukri.org/opportunity/",
        'a.ukri-funding-opp__link[rel="bookmark"]',
    ),
    "bdns": (
        "https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias",
        'tbody a[href*="/convocatorias/"]',
    ),
    "ireland": (
        "https://www.researchireland.ie/funding/",
        'div.content:has(h3) a[href*="/funding/"]',
    ),
}


def discover(site, base_url):
    url, reference_selector = PORTALS[site]
    config = Config(
        ModelConfig(base_url, "crawlstr-d1:16k", timeout=180),
        AgentConfig(
            url,
            "funding opportunities",
            "An individual opportunity to apply for funding.",
            ["Grant awards", "News articles", "Directories of opportunities"],
        ),
        BrowserConfig(3, 60, 30000),
        "WARNING",
    )
    result = {
        "site": site,
        "url": url,
        "measured_at": datetime.now(UTC).isoformat(timespec="seconds"),
    }
    try:
        with (
            DecisionClient.open(config.model) as client,
            AgentBrowser.open(config) as browser,
        ):
            CookieAgent(browser, client, max_steps=4).loop()
            links = browser.page.locator(reference_selector).evaluate_all(
                "(links) => links.filter(link => link.getClientRects().length).map(link => link.href)"
            )
            result["reference"] = list(
                dict.fromkeys(urljoin(url, link) for link in links)
            )
            agent = RecordDiscoveryAgent(browser, client, max_steps=4)
            selected = agent.loop()
            collection = agent.compile_collection(selected) if selected else None
            result["discovered"] = (
                [
                    detail_url(row, browser.page.url)
                    for row in iter_record_rows(collection)
                ]
                if collection is not None
                else []
            )
    except (
        ActionException,
        BrowserError,
        NavigationBudgetExhausted,
        httpx.HTTPError,
    ) as exc:
        result["error"] = f"{type(exc).__name__}: {exc}"
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("site", choices=PORTALS)
    parser.add_argument("--base-url", default="http://127.0.0.1:11434/v1")
    args = parser.parse_args()
    print(json.dumps(discover(args.site, args.base_url), ensure_ascii=False))


if __name__ == "__main__":
    main()
