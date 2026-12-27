"""Measure collection selection and saved locators on frozen portal listings."""

import argparse
import json
import random
from pathlib import Path

from crawlstr.agents.records import RecordDiscoveryAgent
from crawlstr.ai.decision import DecisionClient
from crawlstr.browser import AgentBrowser
from crawlstr.browser.collection import iter_record_rows
from crawlstr.config import AgentConfig, BrowserConfig, Config, ModelConfig
from crawlstr.records.pages import detail_url
from crawlstr.workflow import Workflow, WorkflowAction, WorkflowError
from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
LISTINGS = HERE / "listings"
# Change a dependency of each stored selector without removing the cards.
CHANGES = {
    "ukri": "document.getElementById('skipnav-target').textContent = 'Funding opportunities'",
    "wellcome": "document.querySelector('article h3 a').textContent = 'Early career awards'",
    "spri": "document.querySelector('.fl-node-3gjtwhkl54ip').classList.remove('fl-node-3gjtwhkl54ip')",
}


def measure(page, site, fixture, config, discover):
    saved = fixture["workflow"]
    action = saved["pagination"]
    workflow = Workflow(
        saved["start_url"],
        (),
        (),
        saved["collection_selector"],
        WorkflowAction(**action) if action else None,
        saved["pagination_changes_path"],
    )
    expected = fixture["pages"]
    path = LISTINGS / (f"{site}1.html" if len(expected) > 1 else f"{site}.html")
    page.goto(path.as_uri())
    browser = AgentBrowser(page, config)
    result = {}
    if discover:
        with DecisionClient.open(config.model) as client:
            agent = RecordDiscoveryAgent(browser, client, 1)
            records = agent.finish()
            collection = agent.compile_collection(records) if records else None
            result["discovery"] = (
                [
                    detail_url(row, workflow.start_url)
                    for row in iter_record_rows(collection)
                ]
                if collection is not None
                else []
            )
    pagination = workflow.prepare(browser)
    result["replay"] = [
        [detail_url(row, workflow.start_url) for row in rows]
        for _, rows in pagination.iter_pages(1, len(expected))
    ]
    page.goto(path.as_uri())
    page.evaluate("document.body.classList.add('new-theme')")
    control = workflow.prepare(browser)
    result["control"] = [
        detail_url(row, workflow.start_url)
        for row in iter_record_rows(control.collection)
    ] == result["replay"][0]
    page.evaluate(CHANGES[site])
    try:
        workflow.prepare(browser)
    except WorkflowError:
        result["detected"] = True
    else:
        result["detected"] = False
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--discover", action="store_true")
    parser.add_argument("--base-url", default="http://127.0.0.1:11434/v1")
    args = parser.parse_args()
    random.seed(42)
    with sync_playwright() as playwright:
        chromium = playwright.chromium.launch()
        for site in CHANGES:
            page = chromium.new_page()
            page.set_default_timeout(2500)
            fixture = json.loads((LISTINGS / f"{site}.json").read_text())
            config = Config(
                ModelConfig(args.base_url, "crawlstr-d1:16k", timeout=300),
                AgentConfig(
                    fixture["workflow"]["start_url"],
                    "funding opportunities",
                    "An individual opportunity to apply for funding.",
                    None,
                ),
                BrowserConfig(0, 60, 3000),
                "WARNING",
            )
            result = measure(page, site, fixture, config, args.discover)
            print(json.dumps({"site": site, **result}, ensure_ascii=False), flush=True)
            page.close()
        chromium.close()


if __name__ == "__main__":
    main()
