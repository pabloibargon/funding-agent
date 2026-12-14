"""Score saved predictions, with one-to-one matching within each case."""

import json
from collections import Counter
from pathlib import Path
from statistics import mean

from .tasks import FIELDS, LANGS

NAMES = {
    "records": "Record acceptance",
    "boundaries": "Sentence boundaries",
    "statements": "Raw statements",
    "raw_facts": "Facts before filtering",
    "evidence": "Final evidence",
    "schema": "Discovered fields",
    "fixed": "Fixed-label spans",
    "discovered": "Discovered-label spans",
}


def counts(values):
    return Counter(
        tuple(value) if isinstance(value, list) else value for value in values
    )


def score(cases):
    tp = fp = fn = exact = 0
    for case in cases:
        actual, expected = counts(case["predicted"]), counts(case["gold"])
        tp += (actual & expected).total()
        fp += (actual - expected).total()
        fn += (expected - actual).total()
        exact += actual == expected
    return (
        tp,
        fp,
        fn,
        tp / max(tp + fp, 1),
        tp / max(tp + fn, 1),
        2 * tp / max(2 * tp + fp + fn, 1),
        exact / len(cases),
    )


def ranking(cases):
    ranks = [row["rank"] for row in cases]
    return (
        mean(r == 1 for r in ranks),
        mean(r <= 3 for r in ranks),
        mean(1 / r for r in ranks),
    )


def table_row(title, group, cases):
    tp, fp, fn, precision, recall, f1, exact = score(cases)
    return (
        f"| {title} | {group} | {len(cases)} | {tp} | {fp} | {fn} | "
        f"{precision:.1%} | {recall:.1%} | {f1:.1%} | {exact:.1%} |"
    )


def render(cases, runtime):
    lines = [
        "# Real-record grant benchmark",
        "",
        runtime,
        "",
        (
            "Scores pool predictions within each row. "
            "Exact is the share of cases with no misses or extras, including correct empty results. "
            "For record acceptance it equals accuracy. Each schema case covers one source."
        ),
        "",
    ]
    headers = [
        "| Task | Group | Cases | TP | FP | FN | Precision | Recall | F1 | Exact |",
        "|---|---|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    grouped = {task: [c for c in cases if c["task"] == task] for task in NAMES}
    if any(grouped.values()):
        lines.extend(headers)
    for task, batch in grouped.items():
        if batch:
            lines.append(table_row(NAMES[task], "All", batch))
            for lang in LANGS:
                subset = [c for c in batch if c["lang"] == lang]
                if subset:
                    lines.append(table_row(NAMES[task], lang.upper(), subset))
            for source in sorted({c.get("source") for c in batch if c.get("source")}):
                subset = [c for c in batch if c.get("source") == source]
                lines.append(table_row(NAMES[task], source, subset))

    queries = [c for c in cases if c["task"] == "retrieval"]
    if queries:
        lines.extend(
            [
                "",
                "## Passage retrieval",
                "",
                "Each query has one target. Direction runs from query to passage.",
                "",
                "| Direction | Queries | Recall@1 | Recall@3 | MRR |",
                "|---|---:|---:|---:|---:|",
            ]
        )
        directions = {"All": queries}
        for c in queries:
            key = f"{c['lang'].upper()} → {c['target_lang'].upper()}"
            directions.setdefault(key, []).append(c)
            directions.setdefault(c["source"], []).append(c)
        for key, batch in directions.items():
            first, third, mrr = ranking(batch)
            lines.append(
                f"| {key} | {len(batch)} | {first:.1%} | {third:.1%} | {mrr:.3f} |"
            )

    if grouped["schema"]:
        lines += ["", "## Labels retained by schema discovery", ""]
        for c in grouped["schema"]:
            lines.append(f"- **{c['source']}** {', '.join(c['labels']) or '(none)'}")

    if grouped["fixed"] or grouped["discovered"]:
        lines.extend(["", "## Exact character spans by field", "", *headers])
        for task in ("fixed", "discovered"):
            batch = grouped[task]
            if not batch:
                continue
            fields = set(FIELDS) | {span[0] for c in batch for span in c["predicted"]}
            for field in sorted(fields):
                subset = [
                    {
                        key: [span for span in c[key] if span[0] == field]
                        for key in ("gold", "predicted")
                    }
                    for c in batch
                ]
                lines.append(table_row(NAMES[task], field, subset))

    if grouped["evidence"]:
        lines.extend(["", "## Evidence by requested field", "", *headers])
        for entity in sorted({c["entity"] for c in grouped["evidence"]}):
            for task in ("raw_facts", "evidence"):
                subset = [c for c in grouped[task] if c["entity"] == entity]
                lines.append(table_row(NAMES[task], entity, subset))

    lines.extend(
        [
            "",
            "See [the benchmark guide](../README.md) for annotation rules and limitations.",
        ]
    )
    return "\n".join(lines) + "\n"


def save(directory: Path, cases, runtime):
    directory.mkdir(parents=True, exist_ok=True)
    report = render(cases, runtime)
    with (directory / "predictions.jsonl").open("w", encoding="utf-8") as file:
        for case in cases:
            print(json.dumps(case, ensure_ascii=False), file=file)
    (directory / "REPORT.md").write_text(report, encoding="utf-8")


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("predictions", type=Path)
    path = parser.parse_args().predictions
    with path.open(encoding="utf-8") as file:
        print(
            render(
                [json.loads(line) for line in file], f"Rescored from `{path.name}`."
            ),
            end="",
        )
