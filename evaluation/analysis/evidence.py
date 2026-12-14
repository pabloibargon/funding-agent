"""Secondary diagnostic: sentence coverage of saved final evidence blocks."""
import json
import sys
from pathlib import Path
from statistics import mean

ROOT = Path(__file__).resolve().parents[2]


def evaluate(row, blocks):
    sentences = sum(row["sources"], [])
    assert len(set(sentences)) == len(sentences)
    gold = {i for group in row["facts"] for i in group}
    # Require whole annotated segments. Only the first occurrence is credited.
    included = {i for i, sentence in enumerate(sentences) if any(sentence in block for block in blocks)}
    return len(included & gold), len(included - gold), len(gold - included)


def main(path):
    rows = list(map(json.loads, (ROOT / "evaluation/crawlstr/benchmark/data/evidence.jsonl").read_text().splitlines()))
    predictions = {c['id']: c['representatives'] for c in map(json.loads, Path(path).read_text().splitlines()) if c['task'] == 'evidence'}
    assert set(predictions) == {r['id'] for r in rows}
    for mode in ('full', 'final'):
        counts = []
        for row in rows:
            blocks = [' '.join(s) for s in row['sources']] if mode == 'full' else predictions[row['id']]
            counts.append(evaluate(row, blocks))
        tp, fp, fn = map(sum, zip(*counts))
        print(mode, tp, fp, fn, f'P={tp/(tp+fp):.1%} R={tp/(tp+fn):.1%} F1={2*tp/(2*tp+fp+fn):.1%}',
              f'exact={mean(fp==fn==0 for _,fp,fn in counts):.1%}')


if __name__ == '__main__':
    main(sys.argv[1])
