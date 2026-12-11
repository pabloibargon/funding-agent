"""Small structured-output Ollama client, following crawlstr's discovery API."""

import json
from contextlib import contextmanager
from os import getenv

import httpx

from .config import Settings


class Generator:
    def __init__(self, client: httpx.Client, settings: Settings):
        self.client = client
        self.settings = settings

    @classmethod
    @contextmanager
    def open(cls, settings: Settings):
        url = settings.generation_base_url or getenv("OLLAMA_HOST") or settings.crawlstr.embedding.base_url
        with httpx.Client(base_url=url, timeout=settings.generation_timeout) as client:
            yield cls(client, settings)

    def generate(self, instructions: str, data: dict, schema: dict) -> dict:
        response = self.client.post(
            "api/chat",
            json={
                "model": self.settings.generation_model,
                "stream": False,
                "think": False,
                "format": schema,
                "options": {
                    "temperature": 0.1,
                    "seed": 42,
                    "num_ctx": self.settings.generation_context,
                    "num_predict": 2048,
                },
                "messages": [
                    {"role": "system", "content": instructions},
                    {"role": "user", "content": json.dumps(data, ensure_ascii=False)},
                ],
            },
        )
        response.raise_for_status()
        result = response.json()
        if result.get("done_reason") == "length":
            raise RuntimeError("Ollama response truncated; increase context or reduce the batch size")
        return json.loads(result["message"]["content"])
