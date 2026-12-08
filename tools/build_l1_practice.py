#!/usr/bin/env python3
"""문장 연습용 묶음 — 검수·녹음된 옛 L1 회화(R1 의 r1_* 11편)의 턴을 옛 화면(학습 탭·문장 말하기·문장 카드·오늘의 학습)이 읽는 틀로 뽑는다.

  python3 tools/build_l1_practice.py   # assets/data/dialogues/R1/*/r1_*.json → assets/data/dialogues/L1.json

옛 L1 초안 5편(녹음 없음)은 data/dialogues_old/L1_draft.json 에 두고 화면에서 뺐다(2026-12-08 uk 화면 리뷰 2차, fa 와 같은 방식).
회화를 고치면 다시 돌리고 assets/data/version.json 의 db 번호를 올린다(턴을 다시 채움 — 문장 학습 기록이 지워진다).
"""
import glob, json
from pathlib import Path
R = Path(__file__).resolve().parents[1]
FEM = {'Camille', 'Léa', 'Contrôleuse'}
eps, chars = [], {'A': {'name': 'Alex', 'role': '', 'gender': 'male'}}
for f in sorted(glob.glob(str(R / 'assets/data/dialogues/R1/*/r1_*.json'))):
    d = json.loads(Path(f).read_text(encoding='utf-8'))
    sp = d.get('speakers') or {}
    def key(s):
        if s == 'A': return 'A'
        n = sp.get(s, s).strip('{}')
        chars.setdefault(n, {'name': n, 'role': '', 'gender': 'female' if n in FEM else 'male'})
        return n
    eps.append({'id': d['id'], 'title': d['title'], 'emoji': d.get('emoji', '💬'), 'scenario': d.get('scene', ''),
                'turns': [{'num': t['num'], 'speaker': key(t['speaker']), 'es': t['fr'], 'rd': t.get('rd'), 'ko': t.get('ko'),
                           'note': t.get('note'), 'tags': t.get('tags') or []} for t in d['turns']]})
out = {'level': 'L1', 'variety': 'fr_FR', 'version': 'v3-practice', 'schema': 'v2-L1-8turn', 'title': 'L1', 'description': '',
       'characters': chars, 'function_words': [], 'episodes': eps}
(R / 'assets/data/dialogues/L1.json').write_text(json.dumps(out, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
print(len(eps), '편', sum(len(e['turns']) for e in eps), '턴')
