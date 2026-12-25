#!/usr/bin/env python3
"""필수 회화 1편: 전화번호 끝자리를 말하지 않게 고친다(사용자 결정 12-25). 고친 줄 = tv01_phone_fix.json
  python3 data/newdlg/TV/fix_tv01_phone.py data <번역 폴더>   # 앱 묶음 밖(원고 사본·번역 원고)
  python3 data/newdlg/TV/fix_tv01_phone.py assets            # 앱 원고(뒤이어 tools/i18n/pack_ui.py)
"""
import json, sys
from pathlib import Path
R = Path(__file__).resolve().parents[3]; TV = R / 'data/newdlg/TV'; I = R / 'data/i18n'
F = json.loads((TV / 'tv01_phone_fix.json').read_text(encoding='utf-8'))
rd = lambda p: json.loads(p.read_text(encoding='utf-8'))
def wr(p, d, like):  # 원래 파일의 들여쓰기·끝줄을 지킨다
    ind = next((n for n in (None, 0, 1, 2) if json.dumps(rd(p), ensure_ascii=False, indent=n) == like.rstrip('\n')), 1)
    p.write_text(json.dumps(d, ensure_ascii=False, indent=ind) + ('\n' if like.endswith('\n') else ''), encoding='utf-8')
def dlg(p):
    raw = p.read_text(encoding='utf-8'); d = json.loads(raw); d.update(F['top'])
    for t in d['turns']: t.update(F['turns'].get(str(t['num']), {}))
    wr(p, d, raw)
A = R / 'assets/data/dialogues/R1/life/tv_01.json'
if sys.argv[1] == 'assets': dlg(A); sys.exit()
D = rd(A); old = {t['num']: t for t in D['turns']}; W = Path(sys.argv[2])
items = rd(W / 'items.json'); tr = {}
for g in (0, 5, 10, 15): tr.update(rd(W / f'out{g}.json'))
same = lambda n, k: [x for x in (F['turns'][n].get(k),) if x and x != old[int(n)][k]]
pairs = [(D[k], v) for k, v in F['top'].items()] + [(old[int(n)][k], x) for n in F['turns'] for k in ('ko', 'note') for x in same(n, k)]
assert [b for _, b in pairs] == [i['ko'] for i in items]
o2n = dict(pairs); fr = {i['ko']: i.get('fr') for i in items}
T0, T1 = D['title'], F['top']['title']
c = I / 'content_chunks/26.json'; raw = c.read_text(encoding='utf-8'); L = json.loads(raw); hit = 0
for e in L:
    if e['ko'] in o2n:
        hit += 1; e['ko'] = o2n[e['ko']]
        if fr[e['ko']]: e['fr'] = fr[e['ko']]
    elif e.get('fr'):
        for n, t in F['turns'].items():
            if 'fr' in t and e['fr'] == old[int(n)]['fr']: e['fr'] = t['fr']
wr(c, L, raw); print('묶음', hit, '/', len(pairs))
for code, v in tr.items():
    new = {i['ko']: x for i, x in zip(items, v)}
    p = I / f'content_tr/{code}/26.json'; raw = p.read_text(encoding='utf-8'); d = json.loads(raw)
    d = {o2n.get(k, k): new.get(o2n.get(k), x) for k, x in d.items()}; wr(p, d, raw)
    p = TV / f'i18n/{code}.json'; raw = p.read_text(encoding='utf-8'); d = json.loads(raw)
    d = {o2n.get(k, k): new.get(o2n.get(k), x) for k, x in d.items()}; wr(p, d, raw)
    p = I / f'tr/{code}.json'; raw = p.read_text(encoding='utf-8'); d = json.loads(raw)
    d['s'] = {(T1 if k == T0 else k): (new[T1] if k == T0 else x) for k, x in d['s'].items()}; wr(p, d, raw)
p = I / 'ui_src.json'; raw = p.read_text(encoding='utf-8'); u = json.loads(raw)
u['s'] = [T1 if x == T0 else x for x in u['s']]; wr(p, u, raw)
dlg(TV / 'tv_01.json')
