#!/usr/bin/python3
"""L0 「자주 쓰는 문장」(하루 20) → 음성용 편 l0_day01~(턴 = 그날 문장 차례 1~20). 다른 언어 앱의 tools/tts/l0_ep.py 와 같은 꼴.
  python3 tools/tts/l0_ep.py   → data/tts/episodes/l0_dayNN.json(회화 꼴, ttslib.EP 가 읽음) + data/tts/plan/l0_dayNN.json
- 앱은 DialogueAudio.sentenceLine 으로 편 이름이 l0_ 로 시작하는 줄을 문장 글자(text)로 찾는다 — 턴 번호에 기대지 않음.
- 모든 줄이 학습자 말(A): 남성판 am · 여성판 af. 감정은 전부 neutral(따라 말하기용). 문장을 고치면 다시 돌린다."""
import glob, json, os
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src = json.load(open(f'{R}/assets/data/sentences/fr_l0_sentences.json', encoding='utf-8'))['sentences']
os.makedirs(f'{R}/data/tts/episodes', exist_ok=True)
for p in glob.glob(f'{R}/data/tts/episodes/l0_day*.json') + glob.glob(f'{R}/data/tts/plan/l0_day*.json'):
    os.remove(p)
for day in range((len(src) + 19) // 20):
    ep = f'l0_day{day + 1:02d}'; turns, plan = [], {}
    for n, s in enumerate(src[day * 20:day * 20 + 20], 1):
        turns.append({'num': n, 'speaker': 'A', 'fr': s['fr'], 'rd': s.get('rd', ''), 'ko': s['ko'], 'sid': s['id']})
        plan[str(n)] = {'segs': [['neutral', s['fr']]]}
    json.dump({'id': ep, 'title': f'L0 자주 쓰는 문장 {day + 1}일차', 'speakers': {'A': '나'}, 'turns': turns},
              open(f'{R}/data/tts/episodes/{ep}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    json.dump({'ep': ep, 'cast': {}, 'turns': plan}, open(f'{R}/data/tts/plan/{ep}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(ep, len(turns), '줄')
print('합계', len(src))
