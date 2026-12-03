#!/usr/bin/env python3
"""절벽구간 분석(2026-12-01 공지 방식) — 빈도표 data/cliff/fr_lemma_freq.csv 와 앱 회화로 표·그래프 자료를 만든다.
  ~/.venvs/fr/bin/python tools/cliff_fr.py <out.json>
끊는 법은 vi tools/freq/cliff_levels.py 와 같다(끝 = 문턱을 넘기 직전 순위). 분모는 전체 토큰(TOTAL).
회화는 spaCy fr_core_news_sm 으로 원형을 잡아 빈도표 순위와 맞춘다(고유명사·구두점·{name} 제외)."""
import csv, glob, json, re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]
TOTAL = 125880443
rows = list(csv.DictReader(open(R / 'data/cliff/fr_lemma_freq.csv', encoding='utf-8')))
# 감탄사(소리만 내는 말)는 모집단에서 뺀다 — it·es·pt·ru 와 같은 조건(uk 공지 12-02 밤). 인사·대답(merci·bonjour·ouais·ok…)은 낱말로 남긴다.
INTJ = {'oh', 'ah', 'hein', 'ben', 'eh', 'hé', 'euh', 'chut', 'aïe', 'hélas'}
rows = [r for r in rows if r['word'] not in INTJ]
f = [int(r['freq']) for r in rows]
rank = {r['word']: i + 1 for i, r in enumerate(rows)}

def ends(base, start, targets):
    s, out, ti = 0, [], 0
    for i in range(start, len(f)):
        s += f[i]
        while ti < len(targets) and s / base * 100 >= targets[ti]:
            out.append(i); ti += 1
    return out + [None] * (len(targets) - len(out))

def levels(total, vi=False, n=None):
    """vi=False: L2·L3·L4 = 나머지의 60·70·80%(12-01) / vi=True: L2·L3 = 나머지의 30·60%, L4 = 그 뒤 1,200개(12-02 vi 확정)."""
    n = n or len(f)
    a, b = ends(total, 0, [55, 60])
    (l1,) = ends(total - sum(f[:b]), b, [55])
    rest = total - sum(f[:l1]) if l1 else 0
    if not l1: tail = [None] * 3
    elif vi:
        l2, l3 = ends(rest, l1, [30, 60])
        tail = [l2, l3, min(l3 + 1200, n) if l3 else None]
    else: tail = ends(rest, l1, [60, 70, 80])
    return {k: (v if v and v <= n else None) for k, v in zip(['L0', 'L1', 'L2', 'L3', 'L4'], [b, l1] + tail)}   # L0A·L0B 는 L0 하나로(사용자 2026-12-03) — L0 끝 = 전체의 60%

MODES = [('all', '대사 전체 = 100% · 60·70·80%', None, False), ('allv', '대사 전체 = 100% · vi 끊는 법(베트남어 전용)', None, True),
         ('p2000', '상위 2,000개 = 100% · 60·70·80%', 2000, False), ('p2000v', '상위 2,000개 = 100% · vi 끊는 법(베트남어 전용)', 2000, True),
         ('p2500', '원형 상위 2,500개 = 100% · 60·70·80%(it·es·pt·ru 조건)', 2500, False), ('p2500v', '상위 2,500개 = 100% · vi 끊는 법(베트남어 전용 — 쓰지 않음)', 2500, True)]

import spacy
nlp = spacy.load('fr_core_news_sm')
FIX = {'ça': 'cela', 'ca': 'cela', "c'": 'ce', "j'": 'je', "l'": 'le', "d'": 'de', "n'": 'ne', "m'": 'me', "t'": 'te', "s'": 'se', "qu'": 'que',
       'du': 'de', 'des': 'un', 'les': 'le', 'la': 'le', 'une': 'un', 'ma': 'mon', 'mes': 'mon', 'ta': 'ton', 'tes': 'ton', 'sa': 'son', 'ses': 'son',
       'nos': 'notre', 'vos': 'votre', 'aux': 'au', 'elle': 'il', 'elles': 'il', 'ils': 'il', 'cette': 'ce', 'ces': 'ce', 'cet': 'ce', "t'es": 'être'}
def rk(tok):
    for c in (tok.lemma_.lower(), FIX.get(tok.lower_), tok.lower_, FIX.get(tok.lemma_.lower())):
        if c and c in rank: return rank[c]
    return 0
eps = []
for p in sorted(glob.glob(str(R / 'assets/data/dialogues/R[0-5]/*/*.json'))):
    d = json.load(open(p, encoding='utf-8'))
    lines = []
    for t in d['turns']:
        s = re.sub(r'\{name\}', '', t.get('fr') or '').replace('’', "'")
        ks = [rk(x) for x in nlp(s) if not (x.is_punct or x.is_space or x.is_digit or x.pos_ == 'PROPN' or not re.search(r'[a-zà-ÿœ]', x.lower_))]
        if ks: lines.append(ks)
    eps.append({'id': d['id'], 'title': d.get('title', ''), 'region': d['region'], 'lines': lines})

def sent_ranks(s):
    s = re.sub(r'\{name\}', '', s).replace('’', "'")
    return [rk(x) for x in nlp(s) if not (x.is_punct or x.is_space or x.is_digit or x.pos_ == 'PROPN' or not re.search(r'[a-zà-ÿœ]', x.lower_))]
L0S = json.load(open(R / 'assets/data/sentences/fr_l0_sentences.json', encoding='utf-8'))['sentences']
l0ranks = sorted({k for x in L0S for k in sent_ranks(x['fr']) if k})

def cover(end):
    tok = [k for e in eps for l in e['lines'] for k in l]
    ls = [l for e in eps for l in e['lines']]
    known = lambda k: 0 < k <= end
    return round(100 * sum(map(known, tok)) / len(tok), 1), round(100 * sum(all(map(known, l)) for l in ls) / len(ls), 1)
used = {k for e in eps for l in e['lines'] for k in l}

def table(lv, total, tail_to):
    out, prev = [], 0
    names = [n for n in lv if lv[n]] + ['밖']
    for n in names:
        end = lv.get(n) or tail_to
        share = sum(f[prev:end]) / total * 100
        c = cover(end)
        out.append({'level': n, 'from': prev + 1, 'to': end, 'words': end - prev, 'share': round(share, 1), 'cum': round(sum(f[:end]) / total * 100, 1),
                    'per100': round(share / (end - prev) * 100, 2), 'known': c[0], 'lines': c[1],
                    'held': round(100 * sum(1 for k in range(prev + 1, end + 1) if k in used) / (end - prev))})
        prev = end
    return out

def place(lv, e):
    tok = [k for l in e['lines'] for k in l]
    for n, end in lv.items():
        if end and sum(0 < k <= end for k in tok) / len(tok) >= .9: return n
    return '밖'
ntok = sum(len(l) for e in eps for l in e['lines'])
modes = []
for key, label, pop, vi in MODES:
    n = min(pop, len(f)) if pop else len(f); total = sum(f[:n]) if pop else TOTAL
    lv = levels(total, vi, n)
    modes.append({'key': key, 'label': label, 'n': n, 'total': total, 'pop': bool(pop), 'vi': vi, 'ends': lv, 'rows': table(lv, total, n),
                  'place': [place(lv, e) for e in eps]})
out = {'total': TOTAL, 'rows': len(rows), 'tableCum': round(sum(f) / TOTAL * 100, 1), 'modes': modes, 'f': f, 'words': [[r['word'], r['ko']] for r in rows],
       'eps': [{'id': e['id'], 'title': e['title'], 'region': e['region'], 'tok': [k for l in e['lines'] for k in l]} for e in eps],
       'l0ranks': l0ranks, 'l0n': len(L0S),
       'dialogues': len(eps), 'lines': sum(len(e['lines']) for e in eps), 'tokens': ntok,
       'unknown': round(100 * sum(1 for e in eps for l in e['lines'] for k in l if k == 0) / ntok, 1)}
json.dump(out, open(sys.argv[1], 'w', encoding='utf-8'), ensure_ascii=False)
for m in modes:
    print(m['key'], m['ends'])
    for o in m['rows']: print('  ', o)
