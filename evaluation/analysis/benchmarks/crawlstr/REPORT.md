# Real-record grant benchmark

Expanded frozen datasets, 14 December 2026. See evaluation/crawlstr/benchmark/README.md.

Scores pool predictions within each row. Exact is the share of cases with no misses or extras, including correct empty results. For record acceptance it equals accuracy. Each schema case covers one source.

| Task | Group | Cases | TP | FP | FN | Precision | Recall | F1 | Exact |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Record acceptance | All | 36 | 17 | 5 | 1 | 77.3% | 94.4% | 85.0% | 83.3% |
| Record acceptance | EN | 24 | 11 | 0 | 1 | 100.0% | 91.7% | 95.7% | 95.8% |
| Record acceptance | ES | 12 | 6 | 5 | 0 | 54.5% | 100.0% | 70.6% | 58.3% |
| Record acceptance | https://wellcome.org/research-funding/schemes | 6 | 2 | 0 | 1 | 100.0% | 66.7% | 80.0% | 83.3% |
| Record acceptance | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 12 | 6 | 5 | 0 | 54.5% | 100.0% | 70.6% | 58.3% |
| Record acceptance | https://www.ukri.org/opportunity/ | 18 | 9 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | All | 24 | 13 | 3 | 0 | 81.2% | 100.0% | 89.7% | 87.5% |
| Sentence boundaries | EN | 17 | 13 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | ES | 7 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 57.1% |
| Sentence boundaries | https://wellcome.org/research-funding/schemes | 4 | 5 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 7 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 57.1% |
| Sentence boundaries | https://www.ukri.org/opportunity/ | 13 | 8 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Raw statements | All | 24 | 5 | 11 | 20 | 31.2% | 20.0% | 24.4% | 54.2% |
| Raw statements | EN | 17 | 1 | 11 | 20 | 8.3% | 4.8% | 6.1% | 35.3% |
| Raw statements | ES | 7 | 4 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Raw statements | https://wellcome.org/research-funding/schemes | 4 | 0 | 3 | 7 | 0.0% | 0.0% | 0.0% | 25.0% |
| Raw statements | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 7 | 4 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Raw statements | https://www.ukri.org/opportunity/ | 13 | 1 | 8 | 13 | 11.1% | 7.1% | 8.7% | 38.5% |
| Facts before filtering | All | 24 | 5 | 11 | 19 | 31.2% | 20.8% | 25.0% | 54.2% |
| Facts before filtering | EN | 17 | 1 | 11 | 19 | 8.3% | 5.0% | 6.2% | 35.3% |
| Facts before filtering | ES | 7 | 4 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Facts before filtering | https://wellcome.org/research-funding/schemes | 4 | 0 | 3 | 6 | 0.0% | 0.0% | 0.0% | 25.0% |
| Facts before filtering | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 7 | 4 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Facts before filtering | https://www.ukri.org/opportunity/ | 13 | 1 | 8 | 13 | 11.1% | 7.1% | 8.7% | 38.5% |
| Final evidence | All | 24 | 5 | 11 | 19 | 31.2% | 20.8% | 25.0% | 54.2% |
| Final evidence | EN | 17 | 1 | 11 | 19 | 8.3% | 5.0% | 6.2% | 35.3% |
| Final evidence | ES | 7 | 4 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Final evidence | https://wellcome.org/research-funding/schemes | 4 | 0 | 3 | 6 | 0.0% | 0.0% | 0.0% | 25.0% |
| Final evidence | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 7 | 4 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Final evidence | https://www.ukri.org/opportunity/ | 13 | 1 | 8 | 13 | 11.1% | 7.1% | 8.7% | 38.5% |
| Discovered fields | All | 3 | 0 | 12 | 7 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | EN | 2 | 0 | 11 | 6 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | ES | 1 | 0 | 1 | 1 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://wellcome.org/research-funding/schemes | 1 | 0 | 8 | 2 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 1 | 0 | 1 | 1 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://www.ukri.org/opportunity/ | 1 | 0 | 3 | 4 | 0.0% | 0.0% | 0.0% | 0.0% |
| Fixed-label spans | All | 21 | 18 | 66 | 32 | 21.4% | 36.0% | 26.9% | 0.0% |
| Fixed-label spans | EN | 12 | 18 | 42 | 23 | 30.0% | 43.9% | 35.6% | 0.0% |
| Fixed-label spans | ES | 9 | 0 | 24 | 9 | 0.0% | 0.0% | 0.0% | 0.0% |
| Fixed-label spans | https://wellcome.org/research-funding/schemes | 3 | 2 | 8 | 4 | 20.0% | 33.3% | 25.0% | 0.0% |
| Fixed-label spans | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 9 | 0 | 24 | 9 | 0.0% | 0.0% | 0.0% | 0.0% |
| Fixed-label spans | https://www.ukri.org/opportunity/ | 9 | 16 | 34 | 19 | 32.0% | 45.7% | 37.6% | 0.0% |
| Discovered-label spans | All | 21 | 0 | 78 | 50 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | EN | 12 | 0 | 64 | 41 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | ES | 9 | 0 | 14 | 9 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://wellcome.org/research-funding/schemes | 3 | 0 | 37 | 6 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 9 | 0 | 14 | 9 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://www.ukri.org/opportunity/ | 9 | 0 | 27 | 35 | 0.0% | 0.0% | 0.0% | 0.0% |

## Passage retrieval

Each query has one target. Direction runs from query to passage.

| Direction | Queries | Recall@1 | Recall@3 | MRR |
|---|---:|---:|---:|---:|
| All | 48 | 100.0% | 100.0% | 1.000 |
| EN → EN | 12 | 100.0% | 100.0% | 1.000 |
| https://wellcome.org/research-funding/schemes | 6 | 100.0% | 100.0% | 1.000 |
| https://www.ukri.org/opportunity/ | 18 | 100.0% | 100.0% | 1.000 |
| EN → ES | 12 | 100.0% | 100.0% | 1.000 |
| https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 24 | 100.0% | 100.0% | 1.000 |
| ES → EN | 12 | 100.0% | 100.0% | 1.000 |
| ES → ES | 12 | 100.0% | 100.0% | 1.000 |

## Labels retained by schema discovery

- **https://wellcome.org/research-funding/schemes** coapplicants, frequency, funding amount, funding duration, lead applicant career stage, strategic programme, focus area, wellcome discovery awards
- **https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias** event type
- **https://www.ukri.org/opportunity/** closing date, opening date, publication date

## Exact character spans by field

| Task | Group | Cases | TP | FP | FN | Precision | Recall | F1 | Exact |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Fixed-label spans | applicants | 21 | 5 | 16 | 7 | 23.8% | 41.7% | 30.3% | 52.4% |
| Fixed-label spans | budget | 21 | 8 | 4 | 0 | 66.7% | 100.0% | 80.0% | 85.7% |
| Fixed-label spans | deadline | 21 | 0 | 30 | 9 | 0.0% | 0.0% | 0.0% | 4.8% |
| Fixed-label spans | rate | 21 | 0 | 11 | 0 | 0.0% | 0.0% | 0.0% | 52.4% |
| Fixed-label spans | title | 21 | 5 | 5 | 16 | 50.0% | 23.8% | 32.3% | 19.0% |
| Discovered-label spans | applicants | 21 | 0 | 0 | 12 | 0.0% | 0.0% | 0.0% | 42.9% |
| Discovered-label spans | budget | 21 | 0 | 0 | 8 | 0.0% | 0.0% | 0.0% | 61.9% |
| Discovered-label spans | closing date | 21 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 57.1% |
| Discovered-label spans | coapplicants | 21 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 85.7% |
| Discovered-label spans | deadline | 21 | 0 | 0 | 9 | 0.0% | 0.0% | 0.0% | 57.1% |
| Discovered-label spans | event type | 21 | 0 | 14 | 0 | 0.0% | 0.0% | 0.0% | 57.1% |
| Discovered-label spans | focus area | 21 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 85.7% |
| Discovered-label spans | frequency | 21 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 85.7% |
| Discovered-label spans | funding amount | 21 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 90.5% |
| Discovered-label spans | funding duration | 21 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 85.7% |
| Discovered-label spans | lead applicant career stage | 21 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 85.7% |
| Discovered-label spans | opening date | 21 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 57.1% |
| Discovered-label spans | publication date | 21 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 57.1% |
| Discovered-label spans | rate | 21 | 0 | 0 | 0 | 0.0% | 0.0% | 0.0% | 100.0% |
| Discovered-label spans | strategic programme | 21 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 85.7% |
| Discovered-label spans | title | 21 | 0 | 0 | 21 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | wellcome discovery awards | 21 | 0 | 4 | 0 | 0.0% | 0.0% | 0.0% | 85.7% |

## Evidence by requested field

| Task | Group | Cases | TP | FP | FN | Precision | Recall | F1 | Exact |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Facts before filtering | Eligibility criteria | 24 | 5 | 11 | 19 | 31.2% | 20.8% | 25.0% | 54.2% |
| Final evidence | Eligibility criteria | 24 | 5 | 11 | 19 | 31.2% | 20.8% | 25.0% | 54.2% |

See [the benchmark guide](../README.md) for annotation rules and limitations.
