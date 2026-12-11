# Funding application

A domain-specific application on top of the existing `crawlstr` generic extraction
system. This archive is an **additive overlay** for the supplied repository
(commit `e43b7f8f39f41049b2df6fd6eb3b04e7c0fc4488`). It does not contain a modified
copy of `crawlstr`, `pyproject.toml`, `uv.lock`, or the generic schema.

## Run

Extract this archive into the existing repository root. Start the same PostgreSQL,
Ollama embedding, and SystemOne DecisionClient services used by crawlstr. The
existing crawl/extraction pipeline must already have populated `records.metadata`.
The application uses the `Eligibility criteria` field configured in the supplied
crawlstr config; set `eligibility_field` in `src/funding/config.yml` if yours differs.

From the repository root:

```bash
uv sync
uv pip install -r requirements-funding.txt

# One-off offline preprocessing; rerun after material corpus changes.
PYTHONPATH=src uv run --no-sync python -m funding questionnaire

# Complete matching/refinement + opportunity-specific Q&A frontend.
PYTHONPATH=src uv run --no-sync python -m funding app

# Optional interactive terminal workflow (one refinement round).
PYTHONPATH=src uv run --no-sync python -m funding match

# Optional direct grounded Q&A for a stored record ID.
PYTHONPATH=src uv run --no-sync python -m funding qa 123 'Who can apply?'
```

`--no-sync` preserves the extra dependencies installed in the existing uv
environment without requiring a change to the original lockfile. Install `lfm3`
in your Ollama instance if it is not already available. Configuration defaults
inherit the original `crawlstr/config.yml`; `CRAWLSTR_POSTGRES_DSN` is honored.
The Ollama generation endpoint defaults to `OLLAMA_HOST` or the crawlstr embedding
base URL. Change the funding configuration without modifying crawlstr. To use a
custom funding config, put `--config /path/to/config.yml` before the subcommand.

For non-interactive matching, supply `--description '...' --answers answers.json
--no-refine`. `answers.json` is a JSON object mapping question IDs printed by the
questionnaire command to free-text answers. The CLI writes ranked non-excluded
results with evidence and model scores. Log messages go to stderr. Applicant
answers and recommendations are not persisted by the application; Streamlit
keeps them in the current session.

## Architecture

```text
crawlstr (unchanged)                  funding (new)
────────────────────                  ──────────────
records.metadata ────────────────────> conditions.py
                                       clustering.py
                                       questionnaire.py ──> funding.questionnaire
summary embeddings ──────────────────> matching.py
original evidence ───────────────────> eligibility.py (DecisionClient)
linked HTML/PDF/DOCX chunks ─────────> qa.py (grounded answer)
                                       app.py / __main__.py
```

The dependency is one-directional. `FundingStore` reads the generic tables directly
because `PostgresStore.open()` initializes/migrates the generic schema, and its
summary search does not return metadata. The new store does not call that method
or change generic data. It requires the same search path and vector extension as
crawlstr. The database must contain funding opportunities (the current prototype
uses every record; it does not automatically distinguish unrelated domains).

### Offline: questionnaire

- Consume existing extracted evidence groups verbatim. Each top-level group is an
  assessment unit; its `covered` statements are retained as evidence context.
  No re-extraction, funding ontology, or alteration of crawlstr's output.
- Embed unique representative spans using the existing `EmbeddingModel`. Cluster
  using average-linkage agglomerative clustering with cosine distance (default
  threshold 0.35). No LLM or DecisionClient is used to decide cluster membership.
  Singleton clusters and exact duplicate spans across different records retain
  all of their condition-to-record links.
- Generate free-text questions with configurable Ollama (`lfm3` by default).
  Large clusters are processed in bounded batches to avoid oversized prompts.
  Each question maps to the original conditions it helps evaluate; multiple
  questions may map to a single condition. Exact normalized question duplicates
  are merged, not semantically similar questions that might ask different facts.
  The model can identify non-askable conditions. Unmapped conditions are recorded
  and logged, never marked satisfied. Invalid model-produced reference indices
  fail preprocessing instead of saving incorrect links.
- Persist an atomically replaced JSONB artifact in the dedicated PostgreSQL
  `funding.questionnaire` table, including clusters, questions, condition-to-record
  associations, coverage, non-askable and unmapped conditions. A single snapshot
  is deliberately simpler than several join tables or new migrations.
- Rank initial questions by the number of distinct records they cover divided by
  the number of stored records. Ask at most 12 initially (configurable).

Inspect the artifact using SQL:

```sql
SELECT field, generated_at,
       jsonb_array_length(payload->'clusters') AS clusters,
       jsonb_array_length(payload->'questions') AS questions
FROM funding.questionnaire;

SELECT q->>'id' AS id, q->>'question' AS question,
       q->>'coverage' AS coverage
FROM funding.questionnaire,
     LATERAL jsonb_array_elements(payload->'questions') AS q;
```

Condition IDs are content-addressed from the record ID and complete evidence
group, so changed extraction output cannot silently reuse stale associations.
Question IDs are derived from normalized question text. If the crawler changes
its records, regenerate the artifact; an already-open Streamlit session should
be reloaded. If question generation fails, the previous artifact remains intact.

### Online: retrieval and decisions

One free-text organization/interest description is embedded using the same
embedding format as the stored summaries. The top 100 candidates by pgvector
cosine distance are retrieved (configurable). Each original extracted condition
is assessed separately using `DecisionClient.probabilities()`, with all other
representative conditions and the summary provided as context for exceptions
and alternatives. The target's covered evidence is included. This is a
probabilistic assessment of the available evidence, not a formal legal rules
engine. The model is instructed to reject only conclusively violated mandatory
requirements and never infer missing facts.

A decision is accepted when the highest class probability is at least 0.70
(configurable); otherwise it becomes undetermined. The four condition labels
are `satisfied`, `not_satisfied`, `not_applicable`, and `undetermined`.

Record aggregation:

- `ineligible`: any accepted `not_satisfied` decision; exclude from results.
- `uncertain`: any undetermined decision, no extracted evidence, or exclusively
  non-applicable conditions; retain and penalize.
- `eligible`: all assessed conditions satisfied or non-applicable, with at least
  one satisfied condition. Display as **apparently eligible**.

Ranking, with `d` = cosine distance and `w` = eligibility_weight (default 0.25):

```text
semantic = clamp(1 - d / 2, 0, 1)
confidence = min(P(satisfied) + P(not_applicable)) over original conditions
confidence = 0 if no evidence
confidence = min(confidence, 0.5) if uncertain
score = (1 - w) * semantic + w * confidence
```

The eligibility component is a heuristic model score, **not a calibrated
probability that a grant is eligible**. An uncertain but very relevant result may
still outrank an apparently eligible but irrelevant one, as intended. A
high-confidence rejection is filtered regardless of relevance. Eight concurrent
condition requests by default reuse the existing DecisionClient.

### Optional refinement

From the uncertain recommendations, find their actual undetermined condition IDs.
Select unanswered preprocessed questions linked to those IDs and prioritize by
number of distinct affected candidates, then corpus coverage. Ask up to five per
round. Append answers to the profile and reassess all original conditions of
records linked to the newly answered questions, keeping original semantic scores.
The frontend supports repeated rounds, with blank answers skippable. A new search
reassesses all candidates. Question-to-condition links are an approximation; new
facts might also affect records not linked to the question. No runtime question
generation or new crawling takes place.

### Grounded Q&A

Select a recommendation, then ask a question. Retrieve only its summary, HTML
chunks and linked document chunks. Ollama returns factual claims with citation
IDs and exact quotations. Each claim must reference a retrieved ID, contain a
literal quote from the chunk, and pass a DecisionClient support check. Otherwise
abstain; no unverified model answer is displayed. The source URL, section or
PDF page and quote are shown. The last question in the selected opportunity's
chat helps interpret follow-ups. No claims are grounded solely in conversation.

## Tests

```bash
PYTHONPATH=src uv run --no-sync python -m pytest -q tests/funding --confcutdir=tests/funding
```

The deterministic tests use mock model services and in-memory records, including
actual DecisionClient and Ollama HTTP payloads via httpx MockTransport. There is
also an opt-in SQL integration test. Run it against a **disposable** PostgreSQL
with pgvector available and extension creation privileges:

```bash
FUNDING_TEST_DSN='postgresql://postgres@localhost:5432/funding_test' \
PYTHONPATH=src uv run --no-sync python -m pytest -q tests/funding/test_postgres.py --confcutdir=tests/funding
```

The SQL test creates temporary generic tables, exercises the funding snapshot,
search and record-scoped retrieval, and rolls its writes back. It does not start
a crawler. Before using on your corpus, smoke-test the CLI and frontend with
actual services. The live database/model/frontend path was not available in the
archive-generation environment.

## Known limits / choices for review

- Cluster thresholds, batch sizes, question budgets and ranking/decision weights
  are initial heuristics, not tuned parameters. Average-linkage clustering is
  quadratic in the number of distinct condition texts; large corpora may need a
  scalable alternative. Inspect actual clusters first.
- Pure cosine clustering can mix distinct fact requirements or split paraphrases.
  The generated questions may be incomplete, especially with a small LLM. Exact
  deduplication is conservative; unmapped/stale conditions remain assessable but
  may not receive follow-up questions.
- Extraction completeness, alternative pathways, the decision model and the
  evidence verifier can be wrong. Eligibility and source grounding are not
  guaranteed. Long record contexts may hit model limits; no silent truncation
  or blanket exception suppression is added by funding.
- No date/status filtering is implemented: the generic metadata schema is dynamic,
  and the current application does not assume a universal deadline field. Verify
  call status and full official rules. No applicant authentication or persistence.
- Dependencies are additive (scikit-learn and Streamlit); the existing clients and
  all generic source files remain unchanged. The application stores derived
  questionnaire data only, and sends applicant data to the configured model
  endpoints when matching. Use trusted endpoints, especially for sensitive data.
