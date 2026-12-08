#!/usr/bin/env python3
"""학습 자료 뜻풀이 뽑기 — assets/data 의 한국어 뜻풀이·설명을 번역 원본 `data/i18n/content_src/<갈래>.json` 으로.

  python3 tools/i18n/extract_content.py

· 절벽 단어 뜻은 `vocab/lemmas_fr.csv` 의 ko 칸(학습 범위 1,238위까지).
· 갈래 차례 = 배우는 차례(L0 문장 → 문법 → … → 회화). 앞 갈래에 나온 문장은 뒤 갈래에서 뺀다.
· 한글 독음(rd·read·reading 등)·도구 메모(_meta)·낱말 칩(lemmas)·제외 사유(x)는 뽑지 않는다.
· 항목 = {"ko": 한국어, "fr": 같은 칸의 프랑스어(있으면 — 번역할 때 뜻을 잡는 데 쓴다)}.
· 번역 원고 data/i18n/content_tr/<코드>/<갈래>.json {한국어: 번역} → tools/i18n/pack_content.py 가 서버 묶음으로.
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / 'assets/data'
HAN = re.compile('[가-힣]')
VI = re.compile('[a-zA-Zà-ÿÀ-Ÿœæ]')
SKIP = {'rd', 'rd_n', 'rd_f', 'read', 'reading', '_meta', 'lemmas', 'lemmas_f', 'x', 'south', 'north'}
CTX = ('fr', 'tl', 'word', 'text', 'tl_f', 'phrase', 'q', 'a', 'answer', 'lemma', 'form')
AREAS = ['sentences', 'grammar', 'vocab', 'freq', '../curriculum_fr.json', 'dialogues']


def walk(o, out, key=''):
    if isinstance(o, dict):
        ctx = next((o[k] for k in CTX if isinstance(o.get(k), str) and VI.search(o[k]) and not HAN.search(o[k])), '')
        for k, v in o.items():
            if k in SKIP: continue
            if isinstance(v, str):
                if HAN.search(v): out.append((v, ctx))
            else:
                walk(v, out, k)
    elif isinstance(o, list):
        for v in o:
            if isinstance(v, str):
                if HAN.search(v): out.append((v, ''))
            else:
                walk(v, out, key)


def main():
    seen, dst = set(), ROOT / 'data/i18n/content_src'
    dst.mkdir(parents=True, exist_ok=True)
    for a in AREAS:
        files = [DATA / a] if a.endswith('.json') else sorted(Path(p) for p in glob.glob(str(DATA / a / '**/*.json'), recursive=True))
        if a == 'dialogues':   # 앱이 읽는 편만(R0~R5) — 옛 초안 L1.json·_meta.json 은 화면에 안 나옴
            files = [p for p in files if p.parent.parent.name.startswith('R')]
        out = []
        for p in files:
            walk(json.loads(p.read_text(encoding='utf-8')), out)
        if a == 'vocab':   # 절벽 단어 뜻 — CSV(rank,word,reading,ko,…). 앱이 보이는 범위(kWordCap 2,000위)까지
            import csv
            for r in csv.DictReader(open(DATA / 'vocab/lemmas_fr.csv', encoding='utf-8')):
                if int(r["rank"]) <= 2000 and HAN.search(r['ko']): out.append((r['ko'], r['word']))
        rows = []
        for ko, vi in out:
            if ko in seen: continue
            seen.add(ko); rows.append({'ko': ko, 'fr': vi} if vi else {'ko': ko})
        name = Path(a).name.replace('.json', '')
        (dst / f'{name}.json').write_text(json.dumps(rows, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f'{name}: {len(rows)}문장 · {sum(len(r["ko"]) for r in rows):,}글자 · 프랑스어 짝 {sum("fr" in r for r in rows)}')


if __name__ == '__main__':
    main()
