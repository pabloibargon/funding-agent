"""Funding configuration with shared Crawlstr services."""

from dataclasses import dataclass
from pathlib import Path

import yaml
from crawlstr.config import Config as CrawlstrConfig

DEFAULT_CONFIG = Path(__file__).with_name("config.yml")


@dataclass(frozen=True)
class Config:
    crawlstr: CrawlstrConfig
    eligibility_field: str
    general_questions: int
    followup_questions: int
    top_k: int
    decision_threshold: float
    eligibility_weight: float
    workers: int
    qa_chunks: int
    questionnaire_model: str = "qwen3.5:4b"
    questionnaire_context: int = 16384

    @classmethod
    def load(cls, path: Path = DEFAULT_CONFIG) -> "Config":
        data = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
        core = data.pop("crawlstr")
        # Accept the previous flat generation keys in custom YAML files.
        return cls(crawlstr=CrawlstrConfig.from_mapping(core), **data)
