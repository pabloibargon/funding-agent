"""Report predictions and optionally score independent human claim judgments."""

import argparse
import hashlib
import json
import math
from pathlib import Path
from statistics import mean


def claim_id(case, index):
    payload = json.dumps(
        [case["id"], index, case["question"], case["claims"][index]],
        ensure_ascii=False,
        sort_keys=True,
    )
    return hashlib.sha256(payload.encode()).hexdigest()


def render(cases, reviews=None):
    lines = ["# Funding agent benchmark", ""]
    eligibility = [c for c in cases if c["task"] == "eligibility"]
    if eligibility:
        lines += [
            f"Eligibility accuracy: {sum(c['gold'] == c['predicted'] for c in eligibility)}/{len(eligibility)}",
            "",
            "| Status | Support | Precision | Recall | F1 |",
            "|---|---:|---:|---:|---:|",
        ]
        for label in sorted(
            {c["gold"] for c in eligibility} | {c["predicted"] for c in eligibility}
        ):
            tp = sum(
                c["gold"] == label and c["predicted"] == label for c in eligibility
            )
            fp = sum(
                c["gold"] != label and c["predicted"] == label for c in eligibility
            )
            fn = sum(
                c["gold"] == label and c["predicted"] != label for c in eligibility
            )
            lines.append(
                f"| {label} | {tp + fn} | {tp / max(tp + fp, 1):.1%} | {tp / max(tp + fn, 1):.1%} | {2 * tp / max(2 * tp + fp + fn, 1):.1%} |"
            )
    matching = [c for c in cases if c["task"] == "matching"]
    if matching:

        def metrics(key):
            ranks = [
                next(
                    (i for i, rid in enumerate(c[key], 1) if rid in c["relevant"]), None
                )
                for c in matching
            ]
            first = mean(r == 1 for r in ranks)
            third = mean(r is not None and r <= 3 for r in ranks)
            mrr = mean(1 / r if r else 0 for r in ranks)
            ndcg = mean(1 / math.log2(r + 1) if r and r <= 3 else 0 for r in ranks)
            return f"Recall@1 {first:.1%}; Recall@3 {third:.1%}; MRR {mrr:.3f}; NDCG@3 {ndcg:.3f}."

        lines += ["", f"Matching: {len(matching)} profiles; {metrics('ranking')}"]
        if all("semantic_ranking" in c for c in matching):
            lines.append(f"Semantic only: {metrics('semantic_ranking')}")
    qa = [c for c in cases if c["task"] == "qa"]
    if qa:
        claims = [(c, i) for c in qa for i in range(len(c["claims"]))]
        lines += [
            "",
            f"Q&A: {len(qa)} questions; {sum(not c['claims'] for c in qa)} abstentions; {len(claims)} claims.",
        ]
        if all("answerable" in c for c in qa):
            for flag in (True, False):
                subset = [c for c in qa if c["answerable"] == flag]
                if subset:
                    lines.append(
                        f"Answerable={flag}: {sum(not c['claims'] for c in subset)}/{len(subset)} abstentions."
                    )
        if reviews is None:
            lines.append(
                "Faithfulness and answer relevance require independent claim judgments in reviews.jsonl."
            )
        else:
            by_id = {r["claim_id"]: r for r in reviews}
            ids = [claim_id(c, i) for c, i in claims]
            if (
                len(by_id) != len(reviews)
                or set(by_id) != set(ids)
                or any(
                    type(r.get(k)) is not bool
                    for r in reviews
                    for k in ("faithful", "relevant")
                )
            ):
                raise ValueError(
                    "Reviews must contain exactly one boolean judgment per generated claim"
                )
            if claims:
                lines.append(
                    f"Claim faithfulness: {mean(by_id[i]['faithful'] for i in ids):.1%}; claim answer relevance: {mean(by_id[i]['relevant'] for i in ids):.1%}."
                )
            else:
                lines.append(
                    "Claim faithfulness and relevance undefined: no claims generated."
                )
    return "\n".join(lines) + "\n"


def save(output, cases):
    output.mkdir(parents=True, exist_ok=True)
    (output / "predictions.jsonl").write_text(
        "".join(json.dumps(c, ensure_ascii=False) + "\n" for c in cases)
    )
    reviews = [
        {
            "claim_id": claim_id(c, i),
            "case_id": c["id"],
            "question": c["question"],
            "reference": c["reference"],
            "claim": claim,
            "faithful": None,
            "relevant": None,
        }
        for c in cases
        if c["task"] == "qa"
        for i, claim in enumerate(c["claims"])
    ]
    (output / "reviews.jsonl").write_text(
        "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in reviews)
    )
    (output / "REPORT.md").write_text(render(cases))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("predictions", type=Path)
    parser.add_argument("--reviews", type=Path)
    args = parser.parse_args()
    read = lambda p: [json.loads(x) for x in p.read_text().splitlines()]
    print(
        render(read(args.predictions), read(args.reviews) if args.reviews else None),
        end="",
    )
