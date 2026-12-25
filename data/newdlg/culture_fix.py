#!/usr/bin/env python3
"""문화 점검(12-25, READY/culture/fr.md) 상·중 고치기 — 사용자 결정: 글 상·중 모두, 술은 모두 뺌. 한 번 쓰는 도구.
편 → 턴 번호 → (프랑스어, 읽기, 한국어 뜻, 풀이). 바뀐 턴의 lemmas·morph_tags 는 여기서 다시 단다."""
import glob, json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]; sys.path.insert(0, str(ROOT / 'tools'))
T = {
 'r2_life_c1': {4: ("Mdr trop drôle.", "엠데에르 트로 드롤.", "ㅋㅋ 너무 웃겨.", "mdr = ㅋㅋ · trop = 너무 · drôle = 웃긴")},
 'r2_friends_c1': {5: ("Mince, je me suis trompé.", "맹스, 쥬 므 쉬 트롱페.", "이런, 잘못 보냈어.", "mince = 이런 · je me suis trompé = 내가 실수했다")},
 'r2_friends_c2': {9: ("Oh là là, c'est ouf.", "올 랄 라, 쎄 우프.", "세상에, 대박이다.", "oh là là = 세상에 · ouf = 대박인")},
 'l2_meet_06': {2: ("Ouais. Je pense à l'histoire du cinéma français.", "웨. 쥬 빵스 아 리스투아르 뒤 씨네마 프랑쎄.", "응. 프랑스 영화의 역사로 할까 해.", "")},
 'r2_travel_d2': {12: ("Ouais, et maintenant je te ramène chez toi !", "우애, 에 맹트낭 쥬 뜨 라멘 셰 투아!", "응, 이제 내가 너희 집까지 데려다줄게!", "maintenant = 이제 · ramener = 데려다주다")},
 'l1_meet_05': {4: ("OK, on l'attend ici. Donne-moi la main.", "오케, 옹 라땅 이씨. 돈 무아 라 맹.", "좋아, 여기서 같이 기다리자. 손 줘.", ""),
                7: ("Moi, c'est Léo. Mais je te donne pas la main !", "무아, 쎄 레오. 메 쥬 뜨 돈 빠 라 맹!", "난 레오. 그래도 손은 안 줄 거야!", "")},
 'r1_travel_d1': {7: ("Ce train va à Lille. Ne descendez pas !", "쓰 트랭 바 아 릴. 느 데쌍데 파!", "이 기차는 릴행입니다. 내리지 마세요!", "train = 기차 · descendre = 내리다")},
 'l2_shop_05': {5: ("Ah, pardon ! Alors plutôt ces fleurs-là. Elles tiennent deux semaines.", "아, 빠르동! 알로르 쁠뤼또 쎄 플뢰르 라. 엘 띠엔 되 쓰멘.", "아, 죄송해요! 그럼 이 꽃이 낫겠네요. 이 주일은 가요.", "")},
 'r4_study_d1': {9: ("Ouais... et les messages où on dit qu'il est pénible. La honte.", "우애... 에 레 메사주 우 옹 디 낄 에 페니블르. 라 옹트.", "응... 그리고 피곤한 사람이라고 한 메시지들까지. 진짜 창피해.", "pénible = 피곤하게 하는 · la honte = 창피함"),
                 14: ("D'accord, mais la prochaine fois tu vérifies avant. Trop bête.", "다코르, 메 라 프로셴 푸아 뛰 베리피 아방. 트로 베트.", "알겠어, 근데 다음엔 먼저 확인해. 너무 바보 같았어.", "d'accord = 알겠어 · trop = 너무 · bête = 바보 같은")},
 'l3_love_05': {1: ("Alors, ce thé, t'en penses quoi ?", "알로르, 쓰 떼, 땅 빵쓰 꾸아?", "자, 이 차 어떤 것 같아?", ""),
                3: ("C'est exact. Moi, je le trouve un peu jeune, mais excellent quand même.", "쎄 떼그작트. 무아, 쥬 르 트루브 앙 쁘 죈, 메 엑쎌랑 깡 멤.", "맞아. 난 좀 어린 느낌인데, 그래도 훌륭해.", ""),
                4: ("Un peu jeune, oui. Exactement.", "앙 쁘 죈, 위. 에그작뜨망.", "좀 어리지, 응. 정확해.", ""),
                5: ("{name}, c'est de la menthe.", "{name}, 쎄 드 라 망뜨.", "{name}, 이거 민트차야.", "menthe = 민트"),
                6: ("Je sais bien que c'est de la menthe ! Les fruits rouges, c'était une image.", "쥬 쎄 비앵 끄 쎄 드 라 망뜨! 레 프뤼 루쥬, 쎄떼 윈 이마쥬.", "민트인 거 나도 알아! 붉은 과일은 비유였어.", ""),
                7: ("Et ta manière de tenir la tasse ? On dirait qu'elle va t'attaquer.", "에 따 마니에르 드 뜨니르 라 따쓰? 옹 디레 껠 바 따따께.", "그리고 찻잔 잡는 그 방식은 뭐야? 찻잔이 널 공격하기라도 할 것 같네.", ""),
                8: ("Bon, ça va. J'y connais rien. J'ai lu trois lignes sur mon téléphone avant de venir.", None, "그래, 알았어. 나 차 하나도 몰라. 오기 전에 휴대폰으로 세 줄 읽은 게 다야.", None),
                10: ("T'as dit que t'adorais le thé ! Je voulais pas avoir l'air bête.", "따 디 끄 따도레 르 떼! 쥬 불레 빠 자부아르 레르 베뜨.", "네가 차 엄청 좋아한다며! 바보 같아 보이기 싫었단 말이야.", ""),
                12: ("Mais alors… « un peu jeune », ça veut dire quoi ?", "메 알로르… 앙 쁘 죈, 싸 부 디르 꾸아?", "그럼… \"좀 어리다\"는 건 무슨 뜻이야?", ""),
                15: ("Un sacré rendez-vous, ouais. Bon, on prend quoi, maintenant ? Moi, j'ai rêvé d'un jus d'orange toute la soirée.", "앙 싸크레 랑데부, 웨. 봉, 옹 프랑 꾸아, 맹뜨낭? 무아, 줴 레베 댕 쥐 도랑쥬 뚜뜨 라 쑤아레.", "대단한 데이트네, 진짜. 자, 이제 뭐 마실까? 난 저녁 내내 오렌지 주스가 간절했어.", "")},
 'l3_love_01': {9: ("Attends… pourquoi il y a des bougies et deux assiettes sur la table ?", "아땅… 뿌르꾸아 일 리 아 데 부지 에 되 자씨에뜨 쒸르 라 따블르?", "잠깐… 식탁에 촛불이랑 접시 두 개는 왜 있어?", "")},
 'l3_friends_02': {12: ("Ah bon ? Attendez, je vous la remets ! Vous voulez entrer cinq minutes ? Il reste du gâteau.", "아 봉? 아땅데, 쥬 부 라 르메! 부 불레 앙트레 쌩끄 미뉘뜨? 일 레스뜨 뒤 갸또.", "그래요? 잠깐만요, 다시 틀어 드릴게요! 오 분만 들어오실래요? 케이크도 남았어요.", "")},
 'l3_life_03': {12: ("Bon, je te prépare un truc ce soir. Et je t'offre une limonade pour me faire pardonner.", "봉, 쥬 뜨 프레빠르 앵 트뤽 쓰 쑤아르. 에 쥬 또프르 윈 리모나드 뿌르 므 페르 빠르도네.", "알았어, 오늘 저녁에 내가 뭐 만들어 줄게. 그리고 사과하는 뜻으로 레모네이드도 한 병 줄게.", ""),
                13: ("La limonade qui est dans le frigo ? C'est la mienne aussi.", "라 리모나드 끼 에 당 르 프리고? 쎄 라 미엔 오씨.", "냉장고에 있는 그 레모네이드? 그것도 내 거야.", "")},
 'l3_shop_04': {10: ("C'est fichu, je vais mourir de honte. Par pitié, va enlever mon nom.", "쎄 피쉬, 쥬 베 무리르 드 옹뜨. 빠르 삐띠에, 바 앙르베 몽 농.", "망했다, 창피해서 죽을 거야. 제발 가서 내 이름 좀 지워.", None),
                16: ("Bon. Une chanson, une seule. Et c'est toi qui paies les verres.", None, "좋아. 한 곡, 딱 한 곡만이야. 그리고 음료값은 네가 내.", None)},
 'l3_love_02': {12: ("Au fait… tu fais quoi, samedi ?", "오 페뜨… 뛰 페 꾸아, 쌈디?", "그건 그렇고… 토요일에 뭐 해?", ""),
                13: ("Samedi ? Rien. Pourquoi ?", "쌈디? 리앵. 뿌르꾸아?", "토요일? 아무것도 안 해. 왜?", ""),
                14: ("On se revoit ? C'est oui ou c'est non ?", "옹 쓰 르부아? 쎄 위 우 쎄 농?", "또 만날까? 좋아, 싫어?", ""),
                15: ("C'est oui. Mais cette fois, note le code.", None, "좋아. 근데 이번엔 비밀번호 적어 둬.", None)},
}
TOP = {'l3_love_05': {'title': '차를 잘 아는 척하던 두 사람이 첫 데이트에서 서로 들통난다', 'scene': '카페', 'where': '카페', 'emoji': '🍵'}}
EXPR = {'l3_shop_04': ("C'est foutu", "C'est fichu")}
CSV = {'connerie': '헛소리(비속어)', 'saloperie': '쓰레기 같은 것(비속어)', 'déconner': '헛소리하다(비속어)', 'foutu': '망한(거친 말)', 'indien': '인도의',
       'violer': '(법을) 어기다 · 성폭행하다', 'sourd': '청각 장애가 있는', 'aveugle': '시각 장애가 있는', 'débile': '멍청한(모욕적인 말)'}


def main():
    from morph_tag import tag
    src = (ROOT / 'tools/add_lemmas.py').read_text(encoding='utf-8').split('miss = Counter()')[0]  # 불러오면 전 편을 다시 쓰므로 함수·규칙만 가져온다
    A = {'__file__': str(ROOT / 'tools/add_lemmas.py')}; exec(src, A)
    def lemmas(text):
        out, seen = [], set()
        for tok in A['nlp'](A['VAR'].sub(' ', text)):
            if tok.pos_ not in A['KEEP'] or not re.search(r'[a-zà-ÿœæ]', tok.text.lower()) or tok.text.lower() in A['SKIP_SURF']: continue
            b = A['lemma_of'](tok)
            if b in A['SKIP_LEMMA'] or len(b) < 2 or b in seen: continue
            seen.add(b); out.append([tok.text, b, ''])
        return out
    for e, turns in T.items():
        p = glob.glob(str(ROOT / f'assets/data/dialogues/R*/*/{e}.json'))[0]; j = json.load(open(p, encoding='utf-8'))
        for t in j['turns']:
            if t['num'] not in turns: continue
            fr, rd, ko, note = turns[t['num']]; ch = fr != t['fr']
            t['fr'] = fr; t['ko'] = ko
            if rd: t['rd'] = rd
            if note is not None: t['note'] = note
            t['new'] = [x for x in t.get('new', []) if x.lower() in fr.lower()]
            if 'fr_f' in t and ch: t['fr_f'] = fr.replace('trompé', 'trompée'); t['rd_f'] = t['rd']; t['morph_tags_f'] = tag(t['fr_f'])
            if ch: t['morph_tags'] = tag(fr); t['lemmas'] = lemmas(fr)
        j.update(TOP.get(e, {}))
        if e in EXPR: j['expressions'] = [EXPR[e][1] if x == EXPR[e][0] else x for x in j['expressions']]
        if e in EXPR:
            for k in j.get('keys') or []: k['fr'] = EXPR[e][1] if k['fr'] == EXPR[e][0] else k['fr']
        full = ' '.join(t['fr'] for t in j['turns']).lower()
        print(e, '표현 빠짐', [x for x in j['expressions'] if x.lower() not in full], 'where', j.get('where'), 'keys', str(j.get('keys'))[:160])
        open(p, 'w', encoding='utf-8').write(json.dumps(j, ensure_ascii=False, indent=1) + '\n')
    p = ROOT / 'assets/data/vocab/lemmas_fr.csv'; L = p.read_bytes().decode('utf-8').split('\n'); n = 0
    for i, l in enumerate(L):
        c = l.split(',')
        if len(c) > 3 and c[1] in CSV: c[3] = CSV[c[1]]; L[i] = ','.join(c); n += 1
    assert n == len(CSV); p.write_bytes('\n'.join(L).encode('utf-8'))

if __name__ == '__main__': main()
