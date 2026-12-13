"""Referencia BM25 monolingüe y cruzada sin traducción, con desempate estable."""

import json
import math
import re
from collections import Counter
from pathlib import Path
from statistics import mean

root = Path(__file__).resolve().parents[2] / "crawlstr" / "benchmark"
corpus = [
    json.loads(row)
    for row in (root / "data/retrieval.jsonl").read_text(encoding="utf-8").splitlines()
]


def terms(text):
    return re.findall(r"\w+", text.casefold())


documents = [Counter(terms(item["text"])) for item in corpus]
df = Counter(word for d in documents for word in d)
avg_length = mean(d.total() for d in documents)


def score(query, document, k1=1.2, b=0.75):
    normalizer = k1 * (1 - b + b * document.total() / avg_length)
    value = 0.0
    for word in terms(query):
        idf = math.log1p((len(documents) - df[word] + 0.5) / (df[word] + 0.5))
        value += idf * document[word] * (1 + k1) / (document[word] + normalizer)
    return value


results = []
for i, row in enumerate(corpus):
    for lang, query in row["queries"].items():
        scores = [score(query, d) for d in documents]
        order = sorted(range(len(documents)), key=lambda j: -scores[j])
        results.append(
            (lang == row["lang"], order.index(i) + 1, scores[i], max(scores))
        )

for label, same in [
    ("Mismo idioma", True),
    ("Idiomas distintos", False),
    ("Total", None),
]:
    group = [r for r in results if same is None or r[0] == same]
    ranks = [r[1] for r in group]
    print(
        label,
        "n",
        len(group),
        "primeros",
        ranks.count(1),
        "tres primeros",
        sum(r <= 3 for r in ranks),
        "MRR",
        round(mean(1 / r for r in ranks), 3),
        "objetivo sin coincidencias",
        sum(r[2] == 0 for r in group),
        "ninguna coincidencia con el corpus",
        sum(r[3] == 0 for r in group),
    )
