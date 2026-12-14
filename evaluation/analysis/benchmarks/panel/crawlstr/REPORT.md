# Real-record grant benchmark

Six-source panel with four query languages.

Scores pool predictions within each row. Exact is the share of cases with no misses or extras, including correct empty results. For record acceptance it equals accuracy. Each schema case covers one source.

| Task | Group | Cases | TP | FP | FN | Precision | Recall | F1 | Exact |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Record acceptance | All | 36 | 12 | 2 | 6 | 85.7% | 66.7% | 75.0% | 77.8% |
| Record acceptance | EN | 18 | 8 | 0 | 1 | 100.0% | 88.9% | 94.1% | 94.4% |
| Record acceptance | ES | 6 | 3 | 2 | 0 | 60.0% | 100.0% | 75.0% | 66.7% |
| Record acceptance | CA | 6 | 0 | 0 | 3 | 0.0% | 0.0% | 0.0% | 50.0% |
| Record acceptance | EU | 6 | 1 | 0 | 2 | 100.0% | 33.3% | 50.0% | 66.7% |
| Record acceptance | https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 6 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Record acceptance | https://wellcome.org/research-funding/schemes | 6 | 2 | 0 | 1 | 100.0% | 66.7% | 80.0% | 83.3% |
| Record acceptance | https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 6 | 0 | 0 | 3 | 0.0% | 0.0% | 0.0% | 50.0% |
| Record acceptance | https://www.spri.eus/laguntzak/ | 6 | 1 | 0 | 2 | 100.0% | 33.3% | 50.0% | 66.7% |
| Record acceptance | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 6 | 3 | 2 | 0 | 60.0% | 100.0% | 75.0% | 66.7% |
| Record acceptance | https://www.ukri.org/opportunity/ | 6 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | All | 24 | 21 | 0 | 1 | 100.0% | 95.5% | 97.7% | 95.8% |
| Sentence boundaries | EN | 12 | 10 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | ES | 4 | 0 | 0 | 1 | 0.0% | 0.0% | 0.0% | 75.0% |
| Sentence boundaries | CA | 4 | 7 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | EU | 4 | 4 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 4 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | https://wellcome.org/research-funding/schemes | 4 | 5 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 4 | 7 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | https://www.spri.eus/laguntzak/ | 4 | 4 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Sentence boundaries | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 4 | 0 | 0 | 1 | 0.0% | 0.0% | 0.0% | 75.0% |
| Sentence boundaries | https://www.ukri.org/opportunity/ | 4 | 2 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Raw statements | All | 24 | 6 | 13 | 25 | 31.6% | 19.4% | 24.0% | 45.8% |
| Raw statements | EN | 12 | 1 | 8 | 14 | 11.1% | 6.7% | 8.3% | 33.3% |
| Raw statements | ES | 4 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Raw statements | CA | 4 | 0 | 3 | 7 | 0.0% | 0.0% | 0.0% | 25.0% |
| Raw statements | EU | 4 | 2 | 2 | 4 | 50.0% | 33.3% | 40.0% | 50.0% |
| Raw statements | https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 4 | 0 | 3 | 4 | 0.0% | 0.0% | 0.0% | 25.0% |
| Raw statements | https://wellcome.org/research-funding/schemes | 4 | 0 | 3 | 6 | 0.0% | 0.0% | 0.0% | 25.0% |
| Raw statements | https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 4 | 0 | 3 | 7 | 0.0% | 0.0% | 0.0% | 25.0% |
| Raw statements | https://www.spri.eus/laguntzak/ | 4 | 2 | 2 | 4 | 50.0% | 33.3% | 40.0% | 50.0% |
| Raw statements | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 4 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Raw statements | https://www.ukri.org/opportunity/ | 4 | 1 | 2 | 4 | 33.3% | 20.0% | 25.0% | 50.0% |
| Facts before filtering | All | 24 | 6 | 13 | 24 | 31.6% | 20.0% | 24.5% | 45.8% |
| Facts before filtering | EN | 12 | 1 | 8 | 13 | 11.1% | 7.1% | 8.7% | 33.3% |
| Facts before filtering | ES | 4 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Facts before filtering | CA | 4 | 0 | 3 | 7 | 0.0% | 0.0% | 0.0% | 25.0% |
| Facts before filtering | EU | 4 | 2 | 2 | 4 | 50.0% | 33.3% | 40.0% | 50.0% |
| Facts before filtering | https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 4 | 0 | 3 | 4 | 0.0% | 0.0% | 0.0% | 25.0% |
| Facts before filtering | https://wellcome.org/research-funding/schemes | 4 | 0 | 3 | 5 | 0.0% | 0.0% | 0.0% | 25.0% |
| Facts before filtering | https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 4 | 0 | 3 | 7 | 0.0% | 0.0% | 0.0% | 25.0% |
| Facts before filtering | https://www.spri.eus/laguntzak/ | 4 | 2 | 2 | 4 | 50.0% | 33.3% | 40.0% | 50.0% |
| Facts before filtering | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 4 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Facts before filtering | https://www.ukri.org/opportunity/ | 4 | 1 | 2 | 4 | 33.3% | 20.0% | 25.0% | 50.0% |
| Final evidence | All | 24 | 4 | 10 | 26 | 28.6% | 13.3% | 18.2% | 41.7% |
| Final evidence | EN | 12 | 1 | 7 | 13 | 12.5% | 7.1% | 9.1% | 33.3% |
| Final evidence | ES | 4 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Final evidence | CA | 4 | 0 | 3 | 7 | 0.0% | 0.0% | 0.0% | 25.0% |
| Final evidence | EU | 4 | 0 | 0 | 6 | 0.0% | 0.0% | 0.0% | 25.0% |
| Final evidence | https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 4 | 0 | 3 | 4 | 0.0% | 0.0% | 0.0% | 25.0% |
| Final evidence | https://wellcome.org/research-funding/schemes | 4 | 0 | 2 | 5 | 0.0% | 0.0% | 0.0% | 25.0% |
| Final evidence | https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 4 | 0 | 3 | 7 | 0.0% | 0.0% | 0.0% | 25.0% |
| Final evidence | https://www.spri.eus/laguntzak/ | 4 | 0 | 0 | 6 | 0.0% | 0.0% | 0.0% | 25.0% |
| Final evidence | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 4 | 3 | 0 | 0 | 100.0% | 100.0% | 100.0% | 100.0% |
| Final evidence | https://www.ukri.org/opportunity/ | 4 | 1 | 2 | 4 | 33.3% | 20.0% | 25.0% | 50.0% |
| Discovered fields | All | 6 | 0 | 18 | 13 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | EN | 3 | 0 | 15 | 8 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | ES | 1 | 0 | 1 | 1 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | CA | 1 | 0 | 0 | 2 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | EU | 1 | 0 | 2 | 2 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 1 | 0 | 4 | 2 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://wellcome.org/research-funding/schemes | 1 | 0 | 8 | 2 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 1 | 0 | 0 | 2 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://www.spri.eus/laguntzak/ | 1 | 0 | 2 | 2 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 1 | 0 | 1 | 1 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered fields | https://www.ukri.org/opportunity/ | 1 | 0 | 3 | 4 | 0.0% | 0.0% | 0.0% | 0.0% |
| Fixed-label spans | All | 18 | 16 | 48 | 27 | 25.0% | 37.2% | 29.9% | 0.0% |
| Fixed-label spans | EN | 9 | 14 | 29 | 16 | 32.6% | 46.7% | 38.4% | 0.0% |
| Fixed-label spans | ES | 3 | 0 | 8 | 3 | 0.0% | 0.0% | 0.0% | 0.0% |
| Fixed-label spans | CA | 3 | 2 | 6 | 2 | 25.0% | 50.0% | 33.3% | 0.0% |
| Fixed-label spans | EU | 3 | 0 | 5 | 6 | 0.0% | 0.0% | 0.0% | 0.0% |
| Fixed-label spans | https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 3 | 6 | 12 | 6 | 33.3% | 50.0% | 40.0% | 0.0% |
| Fixed-label spans | https://wellcome.org/research-funding/schemes | 3 | 2 | 8 | 4 | 20.0% | 33.3% | 25.0% | 0.0% |
| Fixed-label spans | https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 3 | 2 | 6 | 2 | 25.0% | 50.0% | 33.3% | 0.0% |
| Fixed-label spans | https://www.spri.eus/laguntzak/ | 3 | 0 | 5 | 6 | 0.0% | 0.0% | 0.0% | 0.0% |
| Fixed-label spans | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 3 | 0 | 8 | 3 | 0.0% | 0.0% | 0.0% | 0.0% |
| Fixed-label spans | https://www.ukri.org/opportunity/ | 3 | 6 | 9 | 6 | 40.0% | 50.0% | 44.4% | 0.0% |
| Discovered-label spans | All | 18 | 0 | 88 | 43 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | EN | 9 | 0 | 70 | 30 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | ES | 3 | 0 | 6 | 3 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | CA | 3 | 0 | 0 | 4 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | EU | 3 | 0 | 12 | 6 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 3 | 0 | 24 | 12 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://wellcome.org/research-funding/schemes | 3 | 0 | 37 | 6 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 3 | 0 | 0 | 4 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://www.spri.eus/laguntzak/ | 3 | 0 | 12 | 6 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 3 | 0 | 6 | 3 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | https://www.ukri.org/opportunity/ | 3 | 0 | 9 | 12 | 0.0% | 0.0% | 0.0% | 0.0% |

## Passage retrieval

Each query has one target. Direction runs from query to passage.

| Direction | Queries | Recall@1 | Recall@3 | MRR |
|---|---:|---:|---:|---:|
| All | 72 | 65.3% | 77.8% | 0.746 |
| EN → ES | 3 | 100.0% | 100.0% | 1.000 |
| https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias | 12 | 75.0% | 75.0% | 0.794 |
| EN → EN | 9 | 100.0% | 100.0% | 1.000 |
| https://www.ukri.org/opportunity/ | 12 | 50.0% | 75.0% | 0.645 |
| https://wellcome.org/research-funding/schemes | 12 | 50.0% | 75.0% | 0.635 |
| https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals | 12 | 58.3% | 66.7% | 0.691 |
| EN → EU | 3 | 66.7% | 66.7% | 0.733 |
| https://www.spri.eus/laguntzak/ | 12 | 66.7% | 75.0% | 0.767 |
| EN → CA | 3 | 100.0% | 100.0% | 1.000 |
| https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/ | 12 | 91.7% | 100.0% | 0.944 |
| ES → ES | 3 | 100.0% | 100.0% | 1.000 |
| ES → EN | 9 | 88.9% | 100.0% | 0.944 |
| ES → EU | 3 | 66.7% | 66.7% | 0.750 |
| ES → CA | 3 | 100.0% | 100.0% | 1.000 |
| CA → ES | 3 | 100.0% | 100.0% | 1.000 |
| CA → EN | 9 | 11.1% | 66.7% | 0.424 |
| CA → EU | 3 | 33.3% | 66.7% | 0.583 |
| CA → CA | 3 | 100.0% | 100.0% | 1.000 |
| EU → ES | 3 | 0.0% | 0.0% | 0.178 |
| EU → EN | 9 | 11.1% | 22.2% | 0.260 |
| EU → EU | 3 | 100.0% | 100.0% | 1.000 |
| EU → CA | 3 | 66.7% | 100.0% | 0.778 |

## Labels retained by schema discovery

- **https://ec.europa.eu/info/funding-tenders/opportunities/portal/screen/opportunities/calls-for-proposals** deadline date, opening date, programme, type of action
- **https://wellcome.org/research-funding/schemes** coapplicants, frequency, funding amount, funding duration, lead applicant career stage, strategic programme, focus area, wellcome discovery awards
- **https://www.accio.gencat.cat/ca/serveis/convocatories-dajuts/llistat-ajuts/** (none)
- **https://www.spri.eus/laguntzak/** main themes/topics, programname
- **https://www.subvenciones.gob.es/bdnstrans/GE/es/convocatorias** event type
- **https://www.ukri.org/opportunity/** closing date, opening date, publication date

## Exact character spans by field

| Task | Group | Cases | TP | FP | FN | Precision | Recall | F1 | Exact |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Fixed-label spans | applicants | 18 | 4 | 5 | 6 | 44.4% | 40.0% | 42.1% | 55.6% |
| Fixed-label spans | budget | 18 | 3 | 6 | 0 | 33.3% | 100.0% | 50.0% | 72.2% |
| Fixed-label spans | deadline | 18 | 6 | 18 | 3 | 25.0% | 66.7% | 36.4% | 33.3% |
| Fixed-label spans | rate | 18 | 0 | 7 | 0 | 0.0% | 0.0% | 0.0% | 66.7% |
| Fixed-label spans | title | 18 | 3 | 12 | 18 | 20.0% | 14.3% | 16.7% | 5.6% |
| Discovered-label spans | applicants | 18 | 0 | 0 | 10 | 0.0% | 0.0% | 0.0% | 44.4% |
| Discovered-label spans | budget | 18 | 0 | 0 | 3 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | closing date | 18 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | coapplicants | 18 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | deadline | 18 | 0 | 0 | 9 | 0.0% | 0.0% | 0.0% | 66.7% |
| Discovered-label spans | deadline date | 18 | 0 | 6 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | event type | 18 | 0 | 6 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | focus area | 18 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | frequency | 18 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | funding amount | 18 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 88.9% |
| Discovered-label spans | funding duration | 18 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | lead applicant career stage | 18 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | main themes/topics | 18 | 0 | 7 | 0 | 0.0% | 0.0% | 0.0% | 88.9% |
| Discovered-label spans | opening date | 18 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 66.7% |
| Discovered-label spans | programme | 18 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | programname | 18 | 0 | 5 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | publication date | 18 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | rate | 18 | 0 | 0 | 0 | 0.0% | 0.0% | 0.0% | 100.0% |
| Discovered-label spans | strategic programme | 18 | 0 | 9 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | title | 18 | 0 | 0 | 21 | 0.0% | 0.0% | 0.0% | 0.0% |
| Discovered-label spans | type of action | 18 | 0 | 3 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |
| Discovered-label spans | wellcome discovery awards | 18 | 0 | 4 | 0 | 0.0% | 0.0% | 0.0% | 83.3% |

## Evidence by requested field

| Task | Group | Cases | TP | FP | FN | Precision | Recall | F1 | Exact |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Facts before filtering | Eligibility criteria | 24 | 6 | 13 | 24 | 31.6% | 20.0% | 24.5% | 45.8% |
| Final evidence | Eligibility criteria | 24 | 4 | 10 | 26 | 28.6% | 13.3% | 18.2% | 41.7% |

See [the benchmark guide](../README.md) for annotation rules and limitations.
