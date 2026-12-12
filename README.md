# Funding application

A funding recommendation application built on crawlstr. It reads crawlstr records and stores a generated questionnaire in the `funding` database schema.

## Run

Start the PostgreSQL, Ollama embedding and generation, and SystemOne DecisionClient services used by crawlstr. Populate the database with funding opportunities using the crawler. With the `crawlstr` repository alongside this repository, run:

```bash
uv sync
uv run python -m funding questionnaire
uv run python -m funding app
```

Configure Crawlstr and Funding in `src/funding/config.yml`. Questionnaire generation and Q&A use Crawlstr’s `GenerationClient`. Set `model`, `timeout` (seconds) and `context` (tokens) under `crawlstr.generation`. Its optional `base_url` defaults to `crawlstr.embedding.base_url`. Older files with top-level `generation_model`, `generation_timeout` and `generation_context` still load. Nested keys take precedence.

`CRAWLSTR_POSTGRES_DSN` overrides the configured database. Put `--config /path/to/config.yml` before the subcommand to use another config.

Regenerate the questionnaire after changing the extracted records or eligibility field. Regeneration replaces the existing questionnaire atomically and changes question IDs; reload open Streamlit sessions afterwards. Applicant answers and recommendations are kept only in the current Streamlit session.

## How it works

Offline generation groups similar extracted eligibility conditions using embeddings and generates reusable questions with Ollama. Questions link to their source conditions and are ordered by the number of distinct records they cover. Conditions that cannot be clarified by applicant information may be omitted.

The app embeds the applicant's description to retrieve relevant opportunities, then assesses each extracted condition using the decision model. A conclusive violation excludes a candidate; missing or ambiguous evidence remains uncertain. Results are ranked using semantic relevance and an eligibility score. Optional follow-up questions target unresolved conditions and trigger reassessment of all originally retrieved candidates.

For questions about an opportunity, the app retrieves its summary and associated HTML and document excerpts. Each generated claim must include an exact quotation and pass a support check before it is displayed with its source. Questions are answered independently.

Eligibility assessments and source verification can be wrong. Check the official source for complete rules and current deadlines. The application does not filter closed calls or automatically distinguish unrelated record types. It sends applicant information to the configured model endpoints.
