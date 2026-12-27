"""Audit provenance and follow-up routing from pg_restore --data-only output."""

import sys
from collections import defaultdict

from funding.questionnaire import followup_questions


def read_tables(stream):
    tables = {}
    for line in stream:
        if not line.startswith("COPY "):
            continue
        table = line.split()[1].split(".")[-1]
        rows = tables[table] = []
        for line in stream:
            if line.rstrip() == r"\.":
                break
            # COPY escapes embedded tabs and newlines. Discard embeddings immediately.
            row = line.rstrip("\n").split("\t")
            if table == "content_chunk":
                row = row[:2]
            elif table == "records":
                row = row[:3]
            rows.append(row)
    required = {
        "condition",
        "question",
        "question_condition",
        "content_chunk",
        "section_chunk",
        "document_chunk",
        "records",
        "detail_sections",
        "documents",
        "section_document",
    }
    if any(not tables.get(name) for name in required):
        raise ValueError(
            "Expected the complete COPY output for the evaluation catalogue"
        )
    return tables


def provenance(tables):
    chunks = {
        key for key, text in tables["content_chunk"] if text.strip() and text != r"\N"
    }
    records = {
        key
        for key, _, url in tables["records"]
        if url.startswith(("https://", "http://"))
    }
    sections = {
        key for key, record, *_ in tables["detail_sections"] if record in records
    }
    linked = {doc for section, doc in tables["section_document"] if section in sections}
    documents = {
        key: kind
        for key, _, url, kind, _ in tables["documents"]
        if key in linked and url.startswith(("https://", "http://"))
    }
    # Ordinals identify fragments within a source even in unpaginated formats.
    traced = set()
    for table in ["section_chunk", "document_chunk"]:
        rows = tables[table]
        locators = set()
        valid = 0
        for source, chunk, *pages, ordinal in rows:
            locator = (source, ordinal)
            ok = chunk in chunks and ordinal.isdigit() and locator not in locators
            if table == "section_chunk":
                ok = ok and source in sections
            else:
                ok = ok and source in documents
                if documents.get(source) == "pdf":
                    start, end = pages
                    ok = (
                        ok
                        and start.isdigit()
                        and end.isdigit()
                        and 1 <= int(start) <= int(end)
                    )
            if ok:
                traced.add(chunk)
            valid += ok
            locators.add(locator)
        print(table, valid, "/", len(rows))
    print("traced fragments", len(traced), "/", len(tables["content_chunk"]))


def followups(tables):
    conditions = dict(tables["condition"])
    links = defaultdict(list)
    for question, condition in tables["question_condition"]:
        links[question].append(condition)
    questions = [
        {
            "id": int(key),
            "question": text,
            "condition_ids": links[key],
            "coverage": len({conditions[c] for c in links[key]}),
        }
        for key, text, _ in tables["question"]
        if text.strip()
    ]
    linked = selected = repeated = 0
    for cid, record in conditions.items():
        pending = [
            {
                "id": record,
                "status": "preliminarily_eligible",
                "conditions": [{"id": cid, "status": "undetermined"}],
            }
        ]
        linked += any(cid in q["condition_ids"] for q in questions)
        first = followup_questions(questions, pending, set(), 1)
        if first:
            selected += cid in first[0]["condition_ids"]
            answered = {first[0]["id"]}
            repeated += first[0] in followup_questions(questions, pending, answered, 3)
    print(
        "conditions",
        len(conditions),
        "linked",
        linked,
        "selected",
        selected,
        "repeated",
        repeated,
    )


if __name__ == "__main__":
    data = read_tables(sys.stdin)
    provenance(data)
    followups(data)
