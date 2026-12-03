#!/usr/bin/python3
"""언어감각 익히기 예문 → 음성용 편 sense_L01~(턴 = 그 단계 예문 차례). tools/tts/l0_ep.py 와 같은 꼴.
  python3 tools/tts/sense_ep.py   → data/tts/episodes/sense_LNN.json + data/tts/plan/sense_LNN.json
- 앱은 DialogueAudio.sentenceLine 으로 편 이름이 sense_ 로 시작하는 줄을 문장 글자로 찾는다(없으면 기기 음성).
- 표시 {글|번호} 는 떼고 읽는다. 같은 문장은 한 번만. 모든 줄이 A(남성판 am · 여성판 af), 감정 neutral.
- 돌리기: TTS_TRIES=2 ~/venvs/th/bin/python tools/tts/run_all.py ~/tts_work/fr/sense 5 sense_"""
import glob, json, os, re
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src = json.load(open(f'{R}/assets/data/grammar/sense_course.json', encoding='utf-8'))['levels']
MARK = re.compile(r'\{([^|}]+)\|(\d+)\}')
plain = lambda s: MARK.sub(lambda m: m[1], s)
def walk(o, acc):
    if isinstance(o, dict):
        if isinstance(o.get('fr'), str): acc.append(o)
        for v in o.values(): walk(v, acc)
    elif isinstance(o, list):
        for x in o: walk(x, acc)
os.makedirs(f'{R}/data/tts/episodes', exist_ok=True)
for p in glob.glob(f'{R}/data/tts/episodes/sense_L*.json') + glob.glob(f'{R}/data/tts/plan/sense_L*.json'):
    os.remove(p)
seen, total = set(), 0
for i, lv in enumerate(src, 1):
    rows = []; walk(lv, rows)
    ep = f'sense_L{i:02d}'; turns, plan = [], {}
    for s in rows:
        fr = plain(s['fr']).strip()
        if not fr or fr in seen: continue
        seen.add(fr); n = len(turns) + 1
        turns.append({'num': n, 'speaker': 'A', 'fr': fr, 'rd': plain(s.get('rd', '')), 'ko': plain(s.get('ko', ''))})
        plan[str(n)] = {'segs': [['neutral', fr]]}
    if not turns: continue
    json.dump({'id': ep, 'title': f'언어감각 {lv.get("id", i)} 예문', 'speakers': {'A': '나'}, 'turns': turns},
              open(f'{R}/data/tts/episodes/{ep}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    json.dump({'ep': ep, 'cast': {}, 'turns': plan}, open(f'{R}/data/tts/plan/{ep}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(ep, len(turns), '줄'); total += len(turns)
print('합계', total)
