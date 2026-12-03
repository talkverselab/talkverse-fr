#!/usr/bin/env python3
"""레벨별로 아직 회화에서 못 만난 낱말을 묶음(10편)별로 나눠 적는다 → data/review/shadow/words_<레벨>_b<N>.txt (순위 낱말 뜻).
  ~/.venvs/fr/bin/python tools/shadow_words.py     이미 쓴 섀도잉 편에서 만난 낱말은 뺀다(L2 는 옛 회화 65편에서 만난 것도)."""
import glob, json
from shadow_lib import R, ROWS, START, END, toks
def seen(paths):
    return {k for p in paths for t in json.load(open(p, encoding='utf-8'))['turns'] for _, k in toks(t.get('fr') or '')}


new = seen(glob.glob(str(R / 'data/review/shadow/L*/*.json')))
old = seen(glob.glob(str(R / 'assets/data/dialogues/R[0-5]/*/*.json')))   # 옛 회화는 거의 L4 로 분류돼 L1·L3 낱말은 새 편에서 다시 만나게 한다. 편당 낱말이 많은 L2 만 옛 회화에서 만난 것을 뺀다
for lv, nb in (('L1', 4), ('L2', 3), ('L3', 4)):
    left = [k for k in range(START[lv], END[lv] + 1) if k not in new and not (lv == 'L2' and k in old)]
    print(lv, '남은 낱말', len(left), '/', END[lv] - START[lv] + 1)
    for b in range(nb):
        open(R / f'data/review/shadow/words_{lv}_b{b + 1}.txt', 'w', encoding='utf-8').write(
            ''.join(f"{k}\t{ROWS[k - 1]['word']}\t{ROWS[k - 1]['ko']}\n" for k in left[b::nb]))
