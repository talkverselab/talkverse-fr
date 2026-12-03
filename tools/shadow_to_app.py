#!/usr/bin/env python3
"""새 회화 확정본(data/review/shadow/final/<LV>/) → 앱 회화 자료(assets/data/dialogues/R<n>/<주제>/<id>.json).
  python3 tools/shadow_to_app.py   → 그 뒤 add_lemmas.py · morph_tag.py <새 파일들>
L1→R1 · L2→R2 · L3→R3(화면 이름 L1~L3). 작업 기록 칸(written_by·src·review·must)은 앱 자료에 넣지 않는다."""
import glob, json
from pathlib import Path
R = Path(__file__).resolve().parent.parent
EMO = {'friends': '🤝', 'love': '💘', 'life': '🏠', 'travel': '✈️', 'work': '💼', 'meet': '👋', 'shop': '🛍️', 'hobby': '🎨'}
out = []
for p in sorted(glob.glob(str(R / 'data/review/shadow/final/L[123]/*.json'))):
    d = json.load(open(p, encoding='utf-8'))
    reg = 'R' + d['level'][1]
    a = {'id': d['id'], 'region': reg, 'island': d['part'], 'kind': 'shadow', 'title': d['title'], 'emoji': EMO[d['part']],
         'scene': d.get('where', ''), 'where': d.get('where', ''), 'speakers': d['speakers'], 'register': d.get('register', 'casual'),
         'expressions': [k['fr'] for k in d.get('keys', [])], 'keys': [{k2: k[k2] for k2 in ('fr', 'turn', 'ko') if k2 in k} for k in d.get('keys', [])],
         'turns': [{'num': t['num'], 'speaker': t['speaker'], 'fr': t['fr'], 'rd': t.get('rd', ''), 'ko': t['ko'], 'note': t.get('note', ''),
                    'tags': [], 'new': [], 'emotion': t.get('emotion', '')} for t in d['turns']]}
    q = R / f'assets/data/dialogues/{reg}/{d["part"]}/{d["id"]}.json'
    q.parent.mkdir(parents=True, exist_ok=True)
    json.dump(a, open(q, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    out.append(str(q))
print(len(out))
open(R / 'data/review/shadow/app_files.txt', 'w').write('\n'.join(out) + '\n')
