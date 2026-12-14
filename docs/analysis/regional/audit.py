"""Audit stored content and the rank of one labelled HTML passage per regional record."""

import json
import os
from pathlib import Path
from statistics import mean

from crawlstr.ai.embedding import EmbeddingModel
from crawlstr.config import EmbeddingConfig, PostgresConfig
from crawlstr.records.postgres import PostgresStore

ROOT = Path(__file__).parent
OUTPUT = ROOT.parent / "benchmarks/regional"
TARGETS = {
    "indartu": "Zure enpresa Ezkerralde Hedatuan",
    "industria-digitala": "Euskal Autonomia Erkidegoan jarduera-zentro bat duten",
    "ekintzaile": "pertsona fisikoek edo enpresa sortu berriek sustatutako",
    "renove-smart-industry": "Euskadin jarduera-zentro bat duten enpresentzat",
    "elkartek": "ZTBESko eragileen arteko lankidetzan egindako",
    "hazitek": "Aurrekontua parte-hartzaile bakoitzeko: 250.000",
    "cupons-destrategia": "Els Cupons d'estratègia de creixement van dirigits",
    "ajuts-exploracio-tecnologica": "Els Ajuts d’exploració tecnològica s’adrecen",
    "ajuts-innovacio-tecnologica": "Aquesta línia es dirigeix a empreses que tinguin",
    "ajuts-rd": "Els Ajuts a projectes d'R+D están dirigits",
    "ajuts-startup-capital": "Aquest ajut es dirigeix a startups",
    "ajuts-promocio-internacional": "Els Ajuts de promoció internacional van dirigits",
}
PROMPTS = {
    "en": "Eligibility criteria",
    "eu": "Laguntza eskatzeko baldintzak eta onuradunak",
    "ca": "Requisits per sol·licitar l’ajut i beneficiaris",
}


def audit(store, model):
    vectors = dict(zip(PROMPTS, model.embed(list(PROMPTS.values())), strict=True))
    for url in (ROOT / "urls.txt").read_text().splitlines():
        lang = "eu" if "spri.eus/" in url else "ca"
        label = TARGETS[url.rstrip("/").split("/")[-1]]
        rid, fields = store.connection.execute(
            "SELECT id,metadata FROM records WHERE detail_page_url=%s AND vector_dims(summary_embedding)=768",
            (url,),
        ).fetchone()
        sections = store.get_record(rid)["sections"]
        chunks = {c["id"]: c["text"] for s in sections for c in s["chunks"]}
        docs = {d["id"]: d for s in sections for d in s["documents"]}
        pages = [c for d in docs.values() for c in d["chunks"]]
        assert all(c["page_start"] and c["page_end"] for c in pages)
        assert all(d["chunks"] for d in docs.values())
        (chunk_id,) = [i for i, text in chunks.items() if label in text]
        ranks = {}
        for key in ["en", lang]:
            order = store.connection.execute(
                "SELECT id FROM content_chunk WHERE id=ANY(%s) AND vector_dims(embedding)=768 ORDER BY embedding <=> %s::vector,id",
                (list(chunks), json.dumps(vectors[key])),
            ).fetchall()
            assert len(order) == len(chunks)
            ranks[key] = order.index((chunk_id,)) + 1
        assert store.connection.execute(
            "SELECT count(*) FROM content_chunk WHERE id=ANY(%s) AND vector_dims(embedding)=768",
            ([c["id"] for c in pages],),
        ).fetchone()[0] == len(pages)
        evidence = fields["Eligibility criteria"]
        yield {
            "id": rid,
            "lang": lang,
            "sections": len(sections),
            "html": len(chunks),
            "documents": len(docs),
            "pdf": len(pages),
            "chunk_id": chunk_id,
            "anchor": label,
            "ranks": ranks,
            "evidence": len(evidence),
            "represented": any(label in e["span"] for e in evidence),
        }


if __name__ == "__main__":
    config = EmbeddingConfig(timeout=300)
    with (
        PostgresStore.open(
            os.getenv("CRAWLSTR_POSTGRES_DSN", PostgresConfig.dsn), config.dimensions
        ) as db,
        EmbeddingModel.open(config) as model,
    ):
        data = list(audit(db, model))
    OUTPUT.mkdir(parents=True, exist_ok=True)
    (OUTPUT / "audit.jsonl").write_text(
        "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in data)
    )
    for lang in ["ca", "eu"]:
        group = [r for r in data if r["lang"] == lang]
        print(
            lang,
            {
                k: sum(r[k] for r in group)
                for k in [
                    "sections",
                    "html",
                    "documents",
                    "pdf",
                    "evidence",
                    "represented",
                ]
            },
        )
        for key in ["en", lang]:
            print(
                key,
                "top4",
                sum(r["ranks"][key] <= 4 for r in group),
                "MRR",
                mean(1 / r["ranks"][key] for r in group),
            )
