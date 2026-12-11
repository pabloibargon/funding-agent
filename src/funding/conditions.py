"""Read the generic extractor's evidence groups without changing them."""

import hashlib
import json
from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True)
class Condition:
    id: str
    record_id: int
    evidence: dict[str, Any]

    @property
    def text(self) -> str:
        return self.evidence["span"]


def conditions(record: dict, field: str) -> list[Condition]:
    groups = (record.get("metadata") or {}).get(field) or []
    result = {}
    for group in groups:
        # Content-address the original evidence, so a recrawl cannot silently
        # map an old question to a different condition at the same ordinal.
        serialized = json.dumps([record["id"], group], sort_keys=True, ensure_ascii=False)
        key = hashlib.sha256(serialized.encode()).hexdigest()
        result[key] = Condition(key, record["id"], group)
    return list(result.values())
