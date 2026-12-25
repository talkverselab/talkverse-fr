#!/usr/bin/env python3
"""학습 자료 뜻풀이 번역 원고 → 서버 묶음.

  python3 tools/i18n/pack_content.py            # 묶음만 만들어 수를 본다(build/i18n_content/<코드>.json)
  python3 tools/i18n/pack_content.py --upload [--only=en,ja]   # 서버 script/fr/i18n_content/<코드>.json 에 올린다

원고 = data/i18n/content_tr/<코드>/*.json {한국어: 번역}. 앱(lib/core/ui_lang.dart)은 고른 언어의 묶음만 받아
화면 문구 묶음 뒤에 얹는다. 그래서 화면 문구와 같은 키는 뺀다(화면 문구가 이긴다).
`{name}` 이 든 문장은 앱이 이름을 넣은 뒤에 그리므로 틀(t)로 보낸다.
"""
import csv
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[^{}]*\}')


def ph_key(x):
    # {낱말|번호} 색칠 표시는 안의 낱말이 번역되므로 번호만 견준다
    return '|' + x.rsplit('|', 1)[1] if '|' in x else x


ONLY = next((a.split('=', 1)[1].split(',') for a in sys.argv if a.startswith('--only=')), None)  # 예: --only=en,ja (끝난 언어만)


def main():
    ui = set(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s'])
    out_dir = ROOT / 'build/i18n_content'
    src_dart = (ROOT / 'lib/services/word_service.dart').read_text(encoding='utf-8').split('kHiddenWords = {')[1].split('};')[0]
    hidden = set(re.findall(r"'([^']+)'", re.sub(r'//.*', '', src_dart)))  # 화면에 나오지 않는 낱말
    with open(ROOT / 'assets/data/vocab/lemmas_fr.csv', encoding='utf-8') as fo:
        words = [(r['word'], r['ko']) for r in csv.DictReader(fo) if r['ko'] and r['ko'] != 'DNA' and r['word'] not in hidden]
    out_dir.mkdir(parents=True, exist_ok=True)
    for d in sorted((ROOT / 'data/i18n/content_tr').iterdir()):
        if not d.is_dir(): continue
        if ONLY and d.name not in ONLY: continue
        s, t, c, empty, han, ph = {}, [], {}, 0, 0, 0
        for p in sorted(d.glob('*.json')):
            for ko, tr in json.loads(p.read_text(encoding='utf-8')).items():
                if '@' in ko:
                    # 「뜻@낱말」 — 한국어 뜻이 같은 낱말끼리 번역이 다를 때(앱 UiLang.trWord 가 먼저 찾는다)
                    if tr and not HAN.search(tr): c[ko] = tr
                    continue
                if ko in ui:
                    # 화면 문구가 이긴다. 다만 겹치는 낱말 뜻(「나」= Me / I)은 "c" 칸에 따로 실어 낱말 화면에서만 쓴다
                    if tr and not HAN.search(tr): c[ko] = tr
                    continue
                if not tr: empty += 1; continue
                if HAN.search(PH.sub('', tr)): han += 1; continue
                if sorted(map(ph_key, PH.findall(ko))) != sorted(map(ph_key, PH.findall(tr))): ph += 1; continue
                if '{name}' in ko:
                    t.append([ko.replace('{name}', '{0}'), tr.replace('{name}', '{0}')])
                else:
                    s[ko] = tr
        # 앱(UiLang.trWord)과 같은 차례로 찾아, 낱말마다 낱말용 번역이 그대로 나오는지 본다(화면 문구 번역이 끼어들면 멈춘다)
        src = {k: v for p in sorted(d.glob('*.json')) for k, v in json.loads(p.read_text(encoding='utf-8')).items()}
        bad = [(w, ko) for w, ko in words if (c.get(f'{ko}@{w}') or c.get(ko) or (None if ko in ui else s.get(ko))) != (src.get(f'{ko}@{w}') or src.get(ko))
               or not (src.get(f'{ko}@{w}') or src.get(ko))]
        if bad: sys.exit(f'{d.name}: 낱말 뜻이 비었거나 화면 문구 번역이 나옴 {len(bad)} {bad[:5]}')
        f = out_dir / f'{d.name}.json'
        f.write_text(json.dumps({'s': s, 't': t, 'c': c}, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
        print(f'{d.name}: 문장 {len(s)} · 겹친 낱말 뜻 {len(c)} · 이름 틀 {len(t)} · 빈 값 {empty} · 한글 남아 뺌 {han} · 자리표 달라 뺌 {ph} · {f.stat().st_size // 1024}KB')
        if '--upload' in sys.argv:
            r = subprocess.run(['npx', '-y', 'wrangler@4', 'r2', 'object', 'put', f'talkverse-art/script/fr/i18n_content/{d.name}.json', '--file', str(f),
                                '--content-type', 'application/json; charset=utf-8', '--remote'], cwd=ROOT, capture_output=True, text=True)
            if r.returncode != 0: sys.exit(f'올리기 실패 {d.name}\n{r.stdout[-300:]}{r.stderr[-300:]}')
            print('  올림')


if __name__ == '__main__':
    main()
