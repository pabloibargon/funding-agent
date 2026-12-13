"""Recuento por registro y comparación de textos literales. Solo biblioteca estándar."""

import json
from collections import Counter, defaultdict
from pathlib import Path

root = Path(__file__).resolve().parents[2] / "crawlstr" / "traces"
trace = root / "06_extraction_extended_validation_20261212T121247_058462Z.jsonl"
events = [json.loads(line) for line in trace.read_text(encoding="utf-8").splitlines()]
assert events[-1]["event"] == "summary" and not events[-1]["incomplete_records"]
records = events[-1]["completed_records"]
for e in events:
    if e["event"] == "ranking_summary":
        print(
            e["record_id"],
            e["html_chunks"],
            e["document_chunks"],
            e["common_pdf_chunks"],
        )
for arm in ("global", "hierarchical"):
    inputs, outputs = defaultdict(set), defaultdict(set)
    totals = defaultdict(Counter)
    for e in events:
        if e["event"] == "candidate" and arm in e["memberships"]:
            inputs[e["record_id"]].add(e["text"])
        if e.get("arm") != arm:
            continue
        if e["event"] == "production_final" and e["mode"] == "compression":
            outputs[e["record_id"]].update(g["span"] for g in e["groups"])
        if e["event"] == "arm_summary":
            r = e["result"]
            t = totals[r["mode"]]
            t.update(
                {k: r[k] for k in ("input_statements", "merges", "production_final")}
            )
            t.update(r["logical_calls"])
            t.update(r["threshold_counts"])
    print(arm, dict(totals))
    for label, sets in (("entradas", inputs), ("salidas", outputs)):
        for i, a in enumerate(records):
            for b in records[i + 1 :]:
                common, union = len(sets[a] & sets[b]), len(sets[a] | sets[b])
                print(label, a, b, common, union, round(common / union, 3))
