#!/usr/bin/env python3
"""뜻풀이 번역 검사:  python3 tools/i18n/check_content.py <코드>  — 묶음마다 없음/어긋남/통과를 보인다."""
import json
import re
import sys
from pathlib import Path
R = Path(__file__).resolve().parents[2] / 'data/i18n'
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
GLOSS = re.compile(r"^([A-Za-zÀ-ÿœ'’]{4,}(?: [A-Za-zÀ-ÿœ'’]+)*) ?= ")
PH = re.compile(r'\{[^{}]*\}')
key = lambda x: '|' + x.rsplit('|', 1)[1] if '|' in x else x
code, bad_n, done = sys.argv[1], 0, 0
chunks = sorted((R / 'content_chunks').glob('*.json'))
for c in chunks:
    p = R / f'content_tr/{code}/{c.name}'
    if not p.exists():
        print(c.stem, '없음'); bad_n += 1; continue
    try:
        d = json.loads(p.read_text(encoding='utf-8'))
    except Exception as e:
        print(c.stem, 'JSON 깨짐', e); bad_n += 1; continue
    ks = [x['ko'] for x in json.loads(c.read_text(encoding='utf-8'))]
    miss = [k for k in ks if k not in d]
    han = [k for k in ks if d.get(k) and HAN.search(PH.sub('', d[k]))]
    ph = [k for k in ks if d.get(k) and sorted(map(key, PH.findall(k))) != sorted(map(key, PH.findall(d[k])))]
    # 「낱말 = 뜻」 줄은 앞의 프랑스어 낱말이 번역에도 남아야 한다 — 빠지면 옆 줄 번역이 밀려 들어간 것(한 줄 밀림)
    gl = [k for k in ks if d.get(k) and (m := GLOSS.match(k)) and m.group(1).lower() not in d[k].lower()]
    empty = sum(1 for k in ks if k in d and not d[k])
    # 「낱말 = 뜻」 짝 수가 원문보다 적으면 짝이 빠졌거나 줄이 밀린 것(2026-12-08 공통 검사)
    pair = [k for k in ks if d.get(k) and k.count(' = ') and d[k].count('=') < k.count(' = ')]
    # 번역 끝에 「 | 프랑스어 원문」이 붙어 온 것(2026-12-26 lo 691줄) — 화면에 그대로 나온다
    tail = [k for k in ks if d.get(k) and d[k].count('|') > k.count('|')]
    if tail:
        print(c.stem, f'원문 꼬리 {len(tail)}', tail[:3]); bad_n += 1; continue
    if len(gl) > 2:
        print(c.stem, f'밀림 의심: 「낱말 = 뜻」 줄 {len(gl)}개에서 프랑스어 낱말이 사라짐', gl[:3]); bad_n += 1; continue
    if pair:
        print(c.stem, f'낱말 짝 모자람 {len(pair)}', pair[:3]); bad_n += 1; continue
    if miss or han or ph or empty > len(ks) * 0.15:
        print(c.stem, f'어긋남: 빠진 키 {len(miss)} · 한글 남음 {len(han)} · 자리표 {len(ph)} · 빈 값 {empty}', (han + ph)[:3]); bad_n += 1
    else:
        done += 1
print(f'{code}: 통과 {done}/{len(chunks)}')
