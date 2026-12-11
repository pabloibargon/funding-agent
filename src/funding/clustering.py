"""Pure embedding-based grouping of condition texts across records."""

from collections import defaultdict

from sklearn.cluster import AgglomerativeClustering

from .conditions import Condition


def cluster_conditions(items: list[Condition], embedder, distance: float) -> list[list[Condition]]:
    by_text = defaultdict(list)
    for item in items:
        by_text[item.text].append(item)
    texts = list(by_text)
    if len(texts) < 2:
        return [items] if items else []
    vectors = embedder.embed(texts)
    labels = AgglomerativeClustering(
        n_clusters=None, distance_threshold=distance, metric="cosine", linkage="average"
    ).fit_predict(vectors)
    groups = defaultdict(list)
    for text, label in zip(texts, labels, strict=True):
        groups[int(label)].extend(by_text[text])
    return sorted(groups.values(), key=lambda group: (-len({c.record_id for c in group}), group[0].id))
