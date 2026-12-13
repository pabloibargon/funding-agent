# Funding Agent

Funding Agent matches applicants to funding opportunities using records collected
by [Crawlstr](crawlstr/). The application lives in [funding-agent](funding-agent/),
and the accompanying project documentation is in [docs](docs/).

Clone with `git clone --recurse-submodules <repository-url>` to include Crawlstr.

## Questionnaire and application

From the repository root, with the Crawlstr submodule initialized and the configured
PostgreSQL and Ollama services running:

```sh
cd funding-agent
uv sync
uv run python -m funding questionnaire
uv run python -m funding app
```

The questionnaire command discovers applicant attributes from distinct eligibility
excerpts, formulates and validates questions in context, consolidates only directly
judged answer relations, and ranks reusable intake questions across distinct sets of
conditions. The remaining questions are used for targeted follow-ups. Questions and
condition links are replaced atomically in PostgreSQL after successful generation.
There is no intermediate draft, publication command or diagnostic JSON. Existing
questions remain unchanged if generation fails or the source conditions have changed
when checked before saving. An empty source corpus is rejected; an empty valid bank
can be stored. Restart existing Streamlit sessions after regeneration.

Progress and selected intake questions are logged at INFO; use
`uv run python -m funding --verbose questionnaire` for individual field, question
and pair decisions. Use `--config PATH` before the command to select another YAML.
The questionnaire uses `questionnaire_model` and `questionnaire_context` from the
configuration; eligibility and Q&A keep their existing models. Model-generated
questions, relation decisions and broadness scores are approximate and may miss or
misclassify facts. Condition links describe inferred relevance, not verified coverage.

Run deterministic questionnaire regression tests with
`uv run python -m unittest discover -s tests -v` from `funding-agent`.

## Opportunity Q&A

Chat is restricted to the currently selected opportunity. Retrieval always includes
its summary and ranks its HTML chunks and exclusively linked documents. Documents
linked from multiple records are excluded: a document link alone does not establish
which call-specific provisions apply. This intentionally sacrifices coverage of
shared guidance. An exclusive link is not proof of applicability either; the
existing decision model must check applicability to the selected summary as well
as relevance and factual support. This is a conservative filter, not a guarantee
of semantic accuracy.

The last three turns of that opportunity's chat may resolve references before
retrieval. Conversation text is not documentary evidence. Quotes must match a
contiguous source span, allowing only whitespace differences, and display the
original span. Supported claims survive rejection of other claims; the UI signals
partial answers and abstains if none survive. The configured models, database
schema and questionnaire/matching behaviour are unchanged. Stage timings and
rejection reasons are logged without logging question or evidence text.

Restart existing Streamlit sessions after updating.
