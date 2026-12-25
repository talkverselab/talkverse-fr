#!/usr/bin/env python3
"""조연 이름표: 역할(Serveur 등) → 프랑스의 흔한 이름(사용자 지시 2026-12-25). 대사는 건드리지 않는다.
앱(_guessGender)이 이름 끝 e = 여성, 아니면 남성으로 목소리를 고르므로 여성은 e 로 끝나고 남성은 e 로 끝나지 않는 이름만 쓴다.
목소리(cast)는 이미 녹음한 계획 data/tts/plan 에서 옮겨 적는다(이름으로는 목소리를 못 찾으므로).
사용: python3 data/newdlg/side_names.py   (이미 바꾼 편은 그대로 둔다)"""
import glob, json, os, re
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
N = {
 'l1_friends_05': {'C': 'Julien'}, 'r1_friends_a1': {'C': 'Gérard'}, 'l1_hobby_05': {'C': 'Alix'}, 'l1_life_01': {'B': 'Nathalie'},
 'tv_05': {'B': 'Valérie'}, 'tv_04': {'B': 'Martine'}, 'l1_love_01': {'C': 'Nicolas'}, 'l1_meet_05': {'C': 'Léo'},
 'l1_shop_01': {'C': 'Pauline'}, 'l1_shop_03': {'C': 'Mathieu'}, 'l1_shop_04': {'C': 'Romain'}, 'l1_shop_05': {'C': 'Florian'},
 'l1_travel_01': {'C': 'Pascal'}, 'l1_travel_03': {'C': 'Émilie'}, 'r1_travel_d1': {'C': 'Sandrine'}, 'l1_work_05': {'C': 'Kevin'},
 'r1_work_d1': {'C': 'Olivier'}, 'l2_friends_03': {'C': 'Isabelle'}, 'l2_friends_06': {'C': 'Thierry'}, 'l2_hobby_03': {'C': 'Vincent'},
 'l2_hobby_05': {'C': 'François'}, 'l2_life_07': {'C': 'Bruno'}, 'l2_love_04': {'C': 'Juliette'}, 'l2_love_07': {'C': 'Adrien'},
 'l2_meet_02': {'C': 'Céline'}, 'l2_meet_04': {'C': 'Françoise'}, 'l2_shop_01': {'C': 'Clément'}, 'l2_shop_03': {'C': 'Justine'},
 'l2_shop_05': {'C': 'Florence'}, 'l2_shop_06': {'C': 'Benjamin'}, 'l2_travel_02': {'C': 'Mathilde'}, 'l2_travel_04': {'C': 'Dominique'},
 'l2_travel_06': {'C': 'Franck'}, 'l2_travel_08': {'C': 'Quentin'}, 'l2_work_02': {'C': 'Caroline'}, 'l2_work_04': {'C': 'Marc'},
 'l2_work_07': {'C': 'Christine'}, 'l3_friends_02': {'C': 'Didier'}, 'r3_friends_a1': {'E': 'Gérard'}, 'l3_hobby_02': {'C': 'Hélène'},
 'l3_hobby_05': {'C': 'Delphine'}, 'l3_life_01': {'C': 'Carole'}, 'l3_life_05': {'C': 'Corinne'}, 'l3_love_03': {'C': 'Amandine'},
 'l3_meet_01': {'C': 'Damien'}, 'l3_meet_05': {'C': 'Catherine'}, 'l3_shop_01': {'C': 'Fabien'}, 'l3_shop_03': {'C': 'Charlotte'},
 'l3_shop_05': {'C': 'Valentin'}, 'l3_travel_01': {'C': 'Patrick'}, 'r3_travel_d1': {'D': 'Sandrine'}, 'l3_work_02': {'C': 'Véronique'},
 'l3_work_04': {'C': 'Claire'}, 'r3_work_d1': {'D': 'Sophie'}, 'r4_culture_b1': {'C': 'Michel'}, 'r4_culture_d1': {'C': 'Alain'},
 'r4_friends_b1': {'C': 'Bernard'}, 'r4_life_d1': {'C': 'Monique'}, 'r4_travel_d1': {'C': 'Virginie'}, 'r4_work_b1': {'C': 'Anne'},
 'r4_work_d1': {'C': 'Julie', 'D': 'Christian'}, 'r5_culture_d1': {'C': 'David'}, 'r5_friends_d1': {'C': 'Stéphanie'},
 'r5_life_b1': {'C': 'Aurélie'}, 'r5_life_d1': {'C': 'Laure'}, 'r5_study_d1': {'C': 'Denis'}, 'r5_travel_b1': {'C': 'Cédric'},
 'r5_travel_d1': {'C': 'Marine'}, 'r5_work_b1': {'C': 'Alice', 'D': 'Daniel'}, 'r5_work_d1': {'C': 'Noémie', 'D': 'Samuel'},
}
# 대사·그림이 여성인데 녹음만 남성이던 두 편은 여성 목소리로 적어 둔다(다시 녹음할 때 쓰임). Alix·Dominique 는 그림과 녹음의 성별이 서로 달라 남녀 모두 쓰는 이름.
VOICE = {'l3_life_01': {'C': 'woman_m'}, 'l3_love_03': {'C': 'woman_y'}, 'tv_04': {'B': 'woman_m'}, 'tv_05': {'B': 'woman_m'}}

def main():
    files = {os.path.basename(p)[:-5]: [p] for p in glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json'))}
    for e in ('tv_04', 'tv_05'): files[e].append(str(ROOT / f'data/newdlg/TV/{e}.json'))
    n = 0
    for ep, names in N.items():
        pl = ROOT / f'data/tts/plan/{ep}.json'
        voice = VOICE.get(ep) or json.loads(pl.read_text(encoding='utf-8'))['cast']
        for k, v in names.items():
            assert v.endswith('e') == voice[k].startswith('woman'), (ep, k, v, voice[k])
        for p in files[ep]:
            raw = Path(p).read_text(encoding='utf-8'); old = json.loads(raw)
            m = re.search(r'"speakers":\s*\{[^{}]*(?:\{name\}[^{}]*)*\}', raw); b = m.group(0)
            for k, v in names.items():
                b, c = re.subn(r'("%s":\s*)"[^"]*"' % k, lambda x: x.group(1) + json.dumps(v, ensure_ascii=False), b); assert c == 1, (ep, k)
            if 'cast' not in old: b += ', "cast": ' + json.dumps({k: voice[k] for k in names})
            new = raw[:m.start()] + b + raw[m.end():]; j = json.loads(new)
            a, z = dict(old), dict(j); [d.pop(x, None) for d in (a, z) for x in ('speakers', 'cast')]
            assert a == z and j['speakers'].keys() == old['speakers'].keys() and j['speakers']['A'] == '{name}', ep
            if new != raw: Path(p).write_text(new, encoding='utf-8'); n += 1
    print('고친 파일', n, '편', len(N), '조연', sum(map(len, N.values())))

if __name__ == '__main__': main()
