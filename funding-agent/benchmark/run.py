"""Run frozen funding-agent benchmark tasks."""
import argparse
import json
from contextlib import ExitStack
from pathlib import Path

import numpy as np
from crawlstr.ai.decision import DecisionClient
from crawlstr.ai.embedding import EmbeddingModel
from crawlstr.ai.generation import GenerationClient
from funding.config import Config
from funding.eligibility import Condition, assess
from funding.matching import evaluate
from funding.qa import OpportunityQA
from .report import save

ROOT = Path(__file__).parent

def rows(name):
    return [json.loads(line) for line in (ROOT / 'data' / f'{name}.jsonl').read_text(encoding='utf-8').splitlines()]

class FrozenStore:
    def __init__(self, corpus):
        self.corpus = {r['id']: r for r in corpus}

    def search_chunks(self, record_id, embedding, limit):
        row = self.corpus[record_id]
        return [dict(citation_id='summary', text=row['summary'], url=row['detail_page_url'] or row['source_url'], heading=None, anchor=None, page_start=None)]

def run(selected, config):
    corpus = rows('corpus')
    with ExitStack() as stack:
        decision = stack.enter_context(DecisionClient.open(config.crawlstr.model))
        if selected & {'matching', 'qa'}:
            embedder = stack.enter_context(EmbeddingModel.open(config.crawlstr.embedding))
        if 'qa' in selected:
            generator = stack.enter_context(GenerationClient.open(config.crawlstr.generation))
        if 'eligibility' in selected:
            for case in rows('eligibility'):
                condition = Condition(case['id'], case['record_id'], {'span': case['condition']})
                result = assess(condition, [condition], case['profile'], decision, config.decision_threshold)
                yield dict(task='eligibility', **case, predicted=result['status'], probabilities=result['probabilities'])
        if 'matching' in selected:
            matrix = np.asarray(embedder.embed([r['summary'] for r in corpus]), dtype=float)
            norms = np.linalg.norm(matrix, axis=1)
            if not np.all(np.isfinite(norms) & (norms > 0)):
                raise ValueError('Invalid corpus embeddings')
            matrix /= norms[:, None]
            excerpts = {c['record_id']: c['condition'] for c in rows('eligibility')}
            for case in rows('matching'):
                vector = np.asarray(embedder.embed([case['description']])[0], dtype=float)
                norm = np.linalg.norm(vector)
                if not np.isfinite(norm) or norm == 0:
                    raise ValueError('Invalid query embedding')
                distances = 1 - matrix @ (vector / norm)
                candidates = [{**r, 'distance': float(d), 'metadata': {config.eligibility_field: [{'span': excerpts[r['id']]}]} if r['id'] in excerpts else {}} for r, d in zip(corpus, distances, strict=True)]
                candidates.sort(key=lambda r: (r['distance'], r['id']))
                ranked = evaluate(candidates[:config.top_k], case['profile'], decision, config)
                yield dict(task='matching', **case, ranking=[r['id'] for r in ranked], results=ranked)
        if 'qa' in selected:
            store = FrozenStore(corpus)
            for case in rows('qa'):
                answer = OpportunityQA(store, embedder, generator, decision, config, case['record_id']).answer(case['question'])
                yield dict(task='qa', **case, claims=answer.claims, complete=answer.complete)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--tasks', nargs='+', choices=['eligibility', 'matching', 'qa'], default=['eligibility', 'matching', 'qa'])
    parser.add_argument('--config', type=Path)
    parser.add_argument('--output', type=Path, default=ROOT / 'latest')
    args = parser.parse_args()
    config = Config.load(args.config) if args.config else Config.load()
    results = []
    for result in run(set(args.tasks), config):
        print(result['task'], result['id'], flush=True)
        results.append(result)
    save(args.output, results)

if __name__ == '__main__':
    main()
