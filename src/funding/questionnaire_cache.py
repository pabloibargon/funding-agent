"""Persist completed offline generation calls so a failed run can be resumed."""

import hashlib
import json
from dataclasses import asdict
from pathlib import Path
from tempfile import NamedTemporaryFile


class CachedGeneration:
    def __init__(self, client, directory: Path):
        self.client = client
        self.config = client.config
        self.directory = directory
        directory.mkdir(parents=True, exist_ok=True)

    def generate(self, data, schema, *, instructions=None, options=None):
        request = [asdict(self.config), data, schema, instructions, options]
        key = hashlib.sha256(json.dumps(request, ensure_ascii=False,
                                        sort_keys=True).encode()).hexdigest()
        path = self.directory / f"{key}.json"
        if path.exists():
            return json.loads(path.read_text(encoding="utf-8"))
        result = self.client.generate(data, schema, instructions=instructions, options=options)
        with NamedTemporaryFile(mode="w", encoding="utf-8", dir=self.directory,
                                delete=False) as file:
            tmp = Path(file.name)
            json.dump(result, file, ensure_ascii=False)
        try:
            tmp.replace(path)
        finally:
            tmp.unlink(missing_ok=True)
        return result
