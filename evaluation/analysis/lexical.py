"""Referencia BM25 monolingüe y cruzada sin traducción, con desempate estable."""

import json
import math
import re
from collections import Counter
from pathlib import Path
from statistics import mean

root = Path(__file__).resolve().parents[2] / "evaluation" / "crawlstr" / "benchmark"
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

# Compare both systems on the same sampled records. Keep the two languages
# together and preserve the original source counts in every bootstrap sample.
if __name__ == "__main__":
    import random
    import sys
    from collections import defaultdict

    if len(sys.argv) > 1:
        predictions = [json.loads(s) for s in Path(sys.argv[1]).read_text().splitlines()]
        ranks = {(r["id"], r["lang"]): r["rank"] for r in predictions if r["task"] == "retrieval"}
        strata = defaultdict(list)
        pairs = iter(results)
        for row in corpus:
            gains = {}
            for lang in row["queries"]:
                same, lexical_rank, *_ = next(pairs)
                semantic_rank = ranks[row["id"], lang]
                gains[same] = int(semantic_rank == 1) - int(lexical_rank == 1)
            strata[row["source"]].append(gains)
        rng = random.Random(20261214)
        samples = []
        for _ in range(10000):
            sample = [g for group in strata.values() for g in rng.choices(group, k=len(group))]
            samples.append([sum(g[same] for g in sample) / len(sample) for same in (True, False)])
        for i, label in enumerate(["Mismo idioma", "Idiomas distintos"]):
            values = sorted(s[i] for s in samples)
            print(label, "diferencia R@1 en puntos porcentuales, percentiles 2,5 y 97,5",
                  round(100 * values[249], 1), round(100 * values[9749], 1))
