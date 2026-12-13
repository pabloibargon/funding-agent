# Funding agent benchmark

The proposal calls for extraction precision/recall/F1, matching ranking, and RAG faithfulness and answer relevance. Crawlstr's benchmark covers extraction; this suite evaluates funding-agent eligibility decisions, matching and Q&A. The frozen corpus contains six summaries from the grants database (Wellcome and UKRI); running the benchmark does not need or modify the database.

From `funding-agent/`, start the configured Ollama services and run:

```sh
uv run python -m benchmark.run
uv run python -m benchmark.run --tasks eligibility matching
uv run python -m benchmark.run --tasks qa --output benchmark/qa-run
uv run python -m benchmark.report benchmark/qa-run/predictions.jsonl --reviews benchmark/qa-run/reviews.jsonl
```

`--config PATH` selects a configuration; `--output PATH` selects the output directory. The configured decision, embedding and generation models are used. Predictions, the initial report and a review template are saved to the output directory. Running again in the same directory overwrites these files, including reviews.

- **Eligibility:** thirteen condition/profile pairs from five summaries, with manually written labels. Accuracy and per-class precision, recall and F1 score the production condition assessor. Empty or incomplete profiles test uncertainty. The conditions are excerpts selected for this benchmark, not necessarily the database's extracted metadata.
- **Matching:** five profiles have one manually selected relevant record each among six candidates. Summary embeddings provide cosine distances, and the production matching function assesses the selected eligibility excerpts and ranks candidates. Recall@1, Recall@3, MRR and NDCG@3 are reported. This measures the frozen candidate set, not database-wide search, and single-target labels do not establish that every other record is irrelevant.
- **Q&A:** eight questions and reference answers cover stated facts and two questions the summaries cannot answer. The production Q&A pipeline uses a frozen store containing only the selected summary. It exercises generation and verification, but not live database chunk retrieval or full-document coverage. Review each generated claim independently: set `faithful` to true only if its cited quote and summary support the claim, including qualifications; set `relevant` to true only if it answers the question. Use the record ID to consult `data/corpus.jsonl` for context. Leave no nulls and do not change claim IDs; then run the report command above. Claim faithfulness and claim answer relevance are the proportions of generated claims marked true. They are human-judged proxies, not Ragas scores; they do not measure completeness. Abstentions are reported separately and do not count as faithful answers. The report rejects missing, extra, duplicate or unreviewed claims.

This is a small, manually selected English-only regression set. Labels and references need independent review before research conclusions; time-sensitive call status and completeness are not evaluated. See `../crawlstr/benchmark/README.md` for extraction and retrieval evaluation and its limitations.
