#!/usr/bin/env python3
"""섀도잉 회화 편 검사(규칙 tools/prompts/dialogue_fr.md). 오류가 있으면 종료 코드 1.
  ~/.venvs/fr/bin/python tools/check_shadow.py <편.json>...      줄마다: 편 id · 턴 · 낱말 · 아는 낱말 % · 레벨 새 낱말 수 · 레벨 밖 낱말 · 오류"""
import json, re, sys
from shadow_lib import ROWS, START, END, toks
SIZE = {'L1': (8, 10, 60, 90, 12, 3, 4, 3), 'L2': (10, 13, 100, 140, 18, 4, 5, 3), 'L3': (12, 16, 150, 200, 25, 5, 7, 4)}   # 턴 최소·최대, 낱말 최소·최대, 턴 최대, 핵심 최소·최대, 레벨 새 낱말 최소
EMO = set('neutral polite stiff cheerful amused teasing excited surprised shout tsukkomi annoyed sad worried flustered shy gentle'.split())
PARTS = set('meet love friends hobby work shop life travel'.split())
RD = re.compile(r'^[가-힣0-9\s,.!?…"·~\-{}_()a-z]*$')
bad = 0
for p in sys.argv[1:]:
    E = []
    try:
        d = json.load(open(p, encoding='utf-8'))
    except Exception as e:
        print(p, 'JSON 오류', e); bad += 1; continue
    lv = d.get('level'); S = SIZE.get(lv)
    if not S:
        print(p, 'level 없음'); bad += 1; continue
    for k in ('id', 'part', 'title', 'where', 'speakers', 'register', 'keys', 'dictee', 'turns'):
        if k not in d: E.append(f'{k} 없음')
    if d.get('part') not in PARTS: E.append('part 값')
    T = d.get('turns', []); n = len(T)
    if not S[0] <= n <= S[1]: E.append(f'턴 {n}')
    tot, types, lens = 0, {}, []
    for i, t in enumerate(T, 1):
        if t.get('num') != i: E.append(f'num {i}')
        if t.get('speaker') not in d.get('speakers', {}): E.append(f'턴 {i} 화자')
        for k in ('fr', 'rd', 'ko'):
            if not t.get(k): E.append(f'턴 {i} {k} 없음')
        if not RD.match(t.get('rd', '')): E.append(f'턴 {i} rd 글자')
        if re.search(r'[\d(]', t.get('fr', '')): E.append(f'턴 {i} 숫자·괄호')
        if t.get('segs'):
            if ' '.join(s[1] for s in t['segs']).replace('  ', ' ') != t['fr'] and ''.join(s[1] for s in t['segs']) != t['fr']: E.append(f'턴 {i} segs≠fr')
            if any(s[0] not in EMO for s in t['segs']): E.append(f'턴 {i} 감정')
        elif t.get('emotion') not in EMO: E.append(f'턴 {i} 감정')
        if bool(t.get('fr_f')) != bool(t.get('rd_f')): E.append(f'턴 {i} fr_f·rd_f 짝')
        tk = toks(t.get('fr', '')); tot += len(tk); lens.append(len(tk))
        for w, k in tk: types.setdefault(k or w, w)
        if len(tk) > S[4]: E.append(f'턴 {i} 낱말 {len(tk)}')
    if not S[2] <= tot <= S[3]: E.append(f'총 낱말 {tot}')
    if lens and (min(lens) > 3 or max(lens) < 8): E.append('턴 길이가 안 섞임')
    known = [k for k in types if isinstance(k, int) and k <= END[lv]]
    out = [types[k] if not isinstance(k, int) else ROWS[k - 1]['word'] for k in types if k not in known]
    new = [k for k in known if k >= START[lv]]
    pct = 100 * len(known) / max(1, len(types))
    if pct < 90 and len(out) > 4: E.append(f'아는 낱말 {pct:.0f}%')
    if len(new) < S[7]: E.append(f'레벨 새 낱말 {len(new)}')
    K = d.get('keys', [])
    if not S[5] <= len(K) <= S[6]: E.append(f'핵심 표현 {len(K)}개')
    for x in K:
        tn = x.get('turn', 0)
        if not (1 <= tn <= n) or x.get('fr', '').lower() not in T[tn - 1].get('fr', '').lower().replace('’', "'"): E.append(f"핵심 「{x.get('fr')}」 턴 {tn} 에 없음")
        if not x.get('ko'): E.append(f"핵심 「{x.get('fr')}」 ko 없음")
    for tn in d.get('dictee', []):
        if not (1 <= tn <= n): E.append(f'dictee {tn}')
    if not 1 <= len(d.get('dictee', [])) <= 2: E.append('dictee 개수')
    have = {ROWS[k - 1]['word'] for k in types if isinstance(k, int)}
    miss = [w for w in d.get('must', []) if w not in have]
    if miss: E.append('넣을 낱말 빠짐 ' + ' '.join(miss))
    print(d.get('id'), f'턴 {n} 낱말 {tot} 아는 {pct:.0f}% 새 {len(new)} 밖 [{" ".join(out)}]', '— ' + ' · '.join(E) if E else 'OK')
    bad += bool(E)
sys.exit(1 if bad else 0)
