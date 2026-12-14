"""Configure the bundled clients and fetch only the models used by this command."""

import json
import os
import sys
from pathlib import Path

import httpx
import yaml
from crawlstr.config import EmbeddingConfig, GenerationConfig
from funding.config import DEFAULT_CONFIG


def prepare_models(client, config, command):
    core = config["crawlstr"]
    installed = {
        m["name"].removesuffix(":latest")
        for m in client.get("/api/tags").raise_for_status().json()["models"]
    }

    def request(endpoint, **payload):
        print(f"{endpoint}: {payload['model']}", flush=True)
        with client.stream("POST", "/api/" + endpoint, json=payload) as response:
            if response.is_error:
                raise RuntimeError(response.read().decode())
            progress = 0
            for line in response.iter_lines():
                result = json.loads(line)
                if "error" in result:
                    raise RuntimeError(result["error"])
                total = result.get("total", 0)
                if total > 10_000_000:
                    percent = result.get("completed", 0) * 100 // total
                    if percent >= progress + 10:
                        progress = percent
                        print(f"{payload['model']} {percent}%")
                if result.get("status") == "success":
                    return
            raise RuntimeError("Model transfer ended without confirmation")

    def pull(name):
        if name.removesuffix(":latest") in installed:
            return
        if name == "crawlstr-d1:16k":
            # Use the same prompt and stop tokens as the evaluation runs.
            base = "hf.co/LiquidAI/d1-2B-GGUF:Q8_0"
            pull(base)
            request(
                "create",
                model=name,
                **{"from": base},
                template=(
                    "<|startoftext|>{{ if .System }}<|im_start|>system\n"
                    "{{ .System }}<|im_end|>\n"
                    "{{ end }}{{ if .Prompt }}<|im_start|>user\n"
                    "{{ .Prompt }}<|im_end|>\n"
                    "{{ end }}<|im_start|>assistant\n{{ .Response }}"
                ),
                parameters={
                    "num_ctx": 16384,
                    "num_batch": 4096,
                    "stop": ["<|startoftext|>", "<|im_start|>", "<|im_end|>"],
                },
            )
        elif name in aliases:
            pull(aliases[name])
            client.post(
                "/api/copy", json={"source": aliases[name], "destination": name}
            ).raise_for_status()
        else:
            request("pull", model=name)
        installed.add(name.removesuffix(":latest"))

    aliases = {
        "d1:2b": "hf.co/LiquidAI/d1-2B-GGUF:Q8_0",
        "qwen3.5:4b": "hf.co/ggml-org/Qwen3.5-4B-GGUF:Q4_K_M",
    }
    pull(core["embedding"]["model"])
    if command == "questionnaire":
        pull(config["questionnaire_model"])
    else:
        pull(core["generation"]["model"])
        pull(core["llm"]["model"])


def main():
    command, *args = sys.argv[1:]
    if command not in {"app", "questionnaire", "crawl"}:
        raise SystemExit("Expected app, questionnaire or crawl")
    config = yaml.safe_load(DEFAULT_CONFIG.read_text())
    if command == "crawl" and args:
        config["crawlstr"] = yaml.safe_load(Path(args.pop(0)).read_text())
    core = config["crawlstr"]
    host = os.environ.get("OLLAMA_HOST", "http://ollama:11434").rstrip("/")
    core["llm"]["base_url"] = host + "/v1"
    for key, default in (
        ("embedding", EmbeddingConfig.model),
        ("generation", GenerationConfig.model),
    ):
        section = core.setdefault(key, {})
        section.setdefault("model", default)
        section["base_url"] = host
    if command == "app":
        config["top_k"] = int(os.environ.get("FUNDING_TOP_K", config["top_k"]))
        if config["top_k"] <= 0:
            raise SystemExit("FUNDING_TOP_K must be positive")
    with httpx.Client(base_url=host, timeout=600) as client:
        prepare_models(client, config, command)
    path = Path("/tmp/funding.yml")
    path.write_text(yaml.safe_dump(core if command == "crawl" else config))
    if command == "app":
        os.environ["FUNDING_CONFIG"] = str(path)
        run = [
            "streamlit",
            "run",
            str(DEFAULT_CONFIG.with_name("app.py")),
            "--server.address=0.0.0.0",
            "--server.headless=true",
        ]
    elif command == "crawl":
        run = ["crawlstr", str(path)]
    else:
        run = ["funding", "--config", str(path), "questionnaire"]
    os.execv(sys.executable, [sys.executable, "-m", *run, *args])


if __name__ == "__main__":
    main()
