"""Funding settings; connection and embedding settings are inherited from crawlstr."""

from dataclasses import dataclass
from pathlib import Path

import yaml

from crawlstr.config import Config

DEFAULT_CONFIG = Path(__file__).with_name("config.yml")


@dataclass(frozen=True)
class Settings:
    crawlstr: Config
    eligibility_field: str = "Eligibility criteria"
    generation_model: str = "lfm3"
    generation_base_url: str | None = None
    generation_timeout: float = 600
    generation_context: int = 8192
    cluster_distance: float = 0.35
    cluster_batch_size: int = 16
    cluster_batch_chars: int = 6000
    general_questions: int = 12
    general_min_coverage: float = 0.0
    followup_questions: int = 5
    top_k: int = 100
    decision_threshold: float = 0.70
    eligibility_weight: float = 0.25
    workers: int = 8
    qa_chunks: int = 6

    @classmethod
    def load(cls, path: Path = DEFAULT_CONFIG) -> "Settings":
        data = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
        core_path = path.parent / data.pop("crawlstr_config", "../crawlstr/config.yml")
        return cls(crawlstr=Config.load(core_path), **data)
