# Six-source evaluation

Record accuracy and recall of annotated boundaries, spans, exact facts and whole sentences.

| Source | Records | Boundaries | Fixed | Discovered | Facts | Sentences before filtering | Sentences retained |
|---|---:|---:|---:|---:|---:|---:|---:|
| BDNS | 4/6 | 0/1 | 0/3 | 0/3 | 3/3 | 3/3 | 3/3 |
| UKRI | 6/6 | 2/2 | 6/12 | 0/12 | 1/5 | 5/5 | 5/5 |
| Wellcome | 5/6 | 5/5 | 2/6 | 0/6 | 0/5 | 6/6 | 5/6 |
| EU | 6/6 | 3/3 | 6/12 | 0/12 | 0/4 | 4/4 | 4/4 |
| ACCIÓ | 3/6 | 7/7 | 2/4 | 0/4 | 0/7 | 7/7 | 7/7 |
| SPRI | 4/6 | 4/4 | 0/6 | 0/6 | 0/6 | 6/6 | 0/6 |
| All | 28/36 | 21/22 | 16/43 | 0/43 | 4/30 | 31/31 | 24/31 |

Retrieval in the small panel and the full catalogue. Each target has four queries.

| Source | Vector @1 of 18 | BM25 @1 of 494 | BM25 @3 | Vector @1 of 494 | Vector @3 |
|---|---:|---:|---:|---:|---:|
| BDNS | 9/12 | 6/12 | 10/12 | 9/12 | 9/12 |
| UKRI | 6/12 | 2/12 | 3/12 | 5/12 | 7/12 |
| Wellcome | 6/12 | 3/12 | 3/12 | 3/12 | 6/12 |
| EU | 7/12 | 3/12 | 3/12 | 7/12 | 8/12 |
| ACCIÓ | 11/12 | 3/12 | 5/12 | 11/12 | 11/12 |
| SPRI | 8/12 | 2/12 | 3/12 | 8/12 | 9/12 |
| All | 47/72 | 19/72 | 27/72 | 43/72 | 50/72 |

| Query language | BM25 @1 | BM25 @3 | Vector @1 | Vector @3 |
|---|---:|---:|---:|---:|
| ca | 4/18 | 5/18 | 8/18 | 13/18 |
| eu | 2/18 | 5/18 | 6/18 | 6/18 |
| es | 3/18 | 4/18 | 15/18 | 15/18 |
| en | 10/18 | 13/18 | 14/18 | 16/18 |

Paired lead at rank 1, in percentage points, resampling targets within each source.
10,000 replicates, seed 42. Percentiles 2.5 and 97.5: 19.4 and 47.2.

Repeated queries at identical vector rank: 38/38.

First result for Basque queries missing the reference at rank one: ACCIÓ 3, SPRI 9.

Per-condition accuracy, first-place matches and response behaviour on the supplied excerpts.

| Source | Eligibility | Semantic | Hybrid | Answered when present | Abstained when missing |
|---|---:|---:|---:|---:|---:|
| BDNS | 4/8 | 2/2 | 2/2 | 2/2 | 2/2 |
| UKRI | 5/8 | 2/2 | 2/2 | 2/2 | 2/2 |
| Wellcome | 5/8 | 2/2 | 2/2 | 2/2 | 2/2 |
| EU | 4/8 | 2/2 | 2/2 | 2/2 | 2/2 |
| ACCIÓ | 4/8 | 2/2 | 2/2 | 2/2 | 2/2 |
| SPRI | 2/8 | 2/2 | 2/2 | 2/2 | 0/2 |
| All | 24/48 | 12/12 | 12/12 | 12/12 | 10/12 |
