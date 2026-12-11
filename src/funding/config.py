"""Funding settings; connection and embedding settings are inherited from crawlstr."""

from dataclasses import dataclass
from pathlib import Path

import yaml
from crawlstr.config import Config

DEFAULT_CONFIG = Path(__file__).with_name("config.yml")


@dataclass(frozen=True)
class Settings:
    crawlstr: Config
    eligibility_field: str
    generation_model: str
    generation_timeout: float
    generation_context: int
    cluster_distance: float
    cluster_batch_size: int
    cluster_batch_chars: int
    general_questions: int
    followup_questions: int
    top_k: int
    decision_threshold: float
    eligibility_weight: float
    workers: int
    qa_chunks: int

    # TODO: i think it should be the other way around, this config under funding key
    # and crawlstr config at root
    @classmethod
    def load(cls, path: Path = DEFAULT_CONFIG) -> "Settings":
        data = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
        core = Config.from_mapping(data.pop("crawlstr"))
        return cls(crawlstr=core, **data)
