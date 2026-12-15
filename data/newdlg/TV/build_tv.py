#!/usr/bin/env python3
"""토크버스 필수 회화 5편(fr, 2026-12-14) 원고 → assets/data/dialogues/R1/<주제>/tv_0N.json.
줄 = (화자, 프랑스어, 한글 독음, 한국어 뜻, 메모, 감정). 사용: python3 data/newdlg/TV/build_tv.py"""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[3]
SERIES = '토크버스 필수 회화'

EPS = [
 dict(id='tv_01', island='life', title='숫자 외우기 필수 회화 · 번호 줄래?', emoji='📱', twist_type='chaos',
  scene='랑그 카페에서 A 가 카미유에게 전화번호를 묻는다. 프랑스 사람은 번호를 두 자리씩 읽는다',
  where='랑그 카페', speakers={'A': '{name}', 'B': 'Camille', 'C': 'Serveur'},
  goal='0~99 숫자: 두 자리씩 읽는 전화번호, soixante-dix(60+10)·quatre-vingts(4×20)', expressions=['deux par deux', 'Allô', "d'accord"],
  turns=[
  ('A', 'Camille, tu me donnes ton numéro ?', '꺄미유, 뛰 므 돈 똥 뉘메로 ?', '카미유, 네 번호 줄래?', 'ton numéro = 네 (전화)번호', 'shy'),
  ('B', "Alors, c'est le zéro six, douze, trente-quatre…", '알로르, 쎄 르 제로 시스, 두즈, 트랑뜨 꺄트르…', '좋아. 영육, 십이, 삼십사…', 'zéro six = 06(휴대폰 번호 앞자리)', 'cheerful'),
  ('A', 'Attends ! Zéro, six, un, deux…', '아땅 ! 제로, 시스, 앙, 두…', '잠깐! 영, 육, 일, 이…', '', 'flustered'),
  ('B', 'Non, on lit les numéros deux par deux.', '농, 옹 리 레 뉘메로 두 빠르 두.', '아니, 번호는 두 자리씩 읽어.', 'deux par deux = 두 개씩 · 12 는 un, deux 가 아니라 douze', 'teasing'),
  ('A', "D'accord. Zéro six, douze, trente-quatre. Et après ?", '다꼬르. 제로 시스, 두즈, 트랑뜨 꺄트르. 에 아프레 ?', '알았어. 영육, 십이, 삼십사. 그다음은?', 'après = 그다음', 'neutral'),
  ('B', 'Cinquante-six, soixante-dix-huit.', '생깡뜨 시스, 수아쌍뜨 디즈 위뜨.', '오십육, 칠십팔.', 'soixante-dix-huit = 60+18 = 78', 'cheerful'),
  ('A', 'Soixante-dix-huit ? Comme soixante plus dix-huit ?', '수아쌍뜨 디즈 위뜨 ? 꼼 수아쌍뜨 쁠뤼스 디즈 위뜨 ?', '칠십팔? 육십 더하기 십팔처럼?', '', 'surprised'),
  ('B', 'Oui, soixante plus dix-huit ! Trop facile !', '위, 수아쌍뜨 쁠뤼스 디즈 위뜨 ! 트로 파씰 !', '응, 육십 더하기 십팔! 완전 쉽지!', 'plus = 더하기 · trop facile = 완전 쉬워', 'amused'),
  ('A', 'Et quatre-vingt-dix-neuf, alors ?', '에 꺄트르 뱅 디즈 뇌프, 알로르 ?', '그럼 구십구는?', 'quatre-vingt-dix-neuf = 4×20+19 = 99', 'worried'),
  ('B', 'Quatre fois vingt, plus dix-neuf. Ça fait quatre-vingt-dix-neuf.', '꺄트르 푸아 뱅, 쁠뤼스 디즈 뇌프. 싸 페 꺄트르 뱅 디즈 뇌프.', '사 곱하기 이십, 더하기 십구. 그래서 구십구.', 'fois = 곱하기', 'teasing'),
  ('A', "C'est du calcul, pas un numéro !", '쎄 뒤 깔뀔, 빠 장 뉘메로 !', '이건 계산이지, 번호가 아니잖아!', 'le calcul = 계산', 'tsukkomi'),
  ('B', 'Appelle-moi ce soir !', '아뺄 무아 스 수아르 !', '오늘 저녁에 전화해!', 'appelle-moi = 나한테 전화해', 'cheerful'),
  ('A', "Allô, Camille ? C'est moi !", '알로, 꺄미유 ? 쎄 무아 !', '여보세요, 카미유? 나야!', 'Allô = (전화) 여보세요', 'excited'),
  ('C', 'Pizzeria Napoli, bonjour ! Je vous écoute ?', '삣제리아 나뽈리, 봉주르 ! 즈 부 제꾸뜨 ?', '피자집 나폴리입니다! 말씀하세요.', '번호를 한 자리 잘못 눌렀다', 'polite'),
 ]),
 dict(id='tv_02', island='friends', title='시간 읽기 필수 회화 · 6시 45분, 영화관 앞', emoji='⏰', twist_type='reveal',
  scene='테오와 영화 약속. 프랑스는 19시처럼 24시간으로 말하고, 6시 45분은 「7시 15분 전」이라고 한다',
  where='영화관 앞', speakers={'A': '{name}', 'B': 'Théo'},
  goal='시간: dix-neuf heures(24시간)·et quart·et demie·moins le quart', expressions=['moins le quart', 'et quart', 'et demie'],
  turns=[
  ('B', 'Le film est à dix-neuf heures.', '르 필름 에 따 디즈 뇌브 외르.', '영화는 19시에 시작해.', 'dix-neuf heures = 19시(저녁 7시)', 'cheerful'),
  ('A', "Dix-neuf heures ? C'est le soir, ça ?", '디즈 뇌브 외르 ? 쎄 르 수아르, 싸 ?', '19시? 저녁이야?', 'le soir = 저녁', 'neutral'),
  ('B', 'Oui. Rendez-vous à sept heures moins le quart ?', '위. 랑데부 아 세뜨 외르 무앵 르 꺄르 ?', '응. 7시 15분 전에 만날까?', 'moins le quart = 15분 전', 'cheerful'),
  ('A', 'Moins le quart… Ça fait sept heures quinze ?', '무앵 르 꺄르… 싸 페 세뜨 외르 깽즈 ?', '15분 전… 7시 15분?', '', 'worried'),
  ('B', "Non ! C'est six heures quarante-cinq.", '농 ! 쎄 시 죄르 꺄랑뜨 생끄.', '아니! 6시 45분이야.', 'quarante-cinq = 45', 'tsukkomi'),
  ('A', 'Et sept heures quinze, alors ?', '에 세뜨 외르 깽즈, 알로르 ?', '그럼 7시 15분은?', '', 'neutral'),
  ('B', 'Sept heures et quart. Et trente, sept heures et demie.', '세뜨 외르 에 꺄르. 에 트랑뜨, 세뜨 외르 에 드미.', '7시 15분은 et quart. 30분은 7시 et demie.', 'et quart = 15분 · et demie = 30분', 'gentle'),
  ('A', 'Compris ! Six heures quarante-cinq, devant le cinéma.', '꽁프리 ! 시 죄르 꺄랑뜨 생끄, 드방 르 씨네마.', '알았어! 6시 45분, 영화관 앞.', 'devant = ~ 앞', 'excited'),
  ('B', 'Il est sept heures cinq ! Tu es où ?', '일 레 세뜨 외르 생끄 ! 뛰 에 우 ?', '7시 5분이야! 너 어디야?', 'Tu es où ? = 어디야?', 'annoyed'),
  ('A', 'Je suis devant le cinéma depuis six heures !', '즈 쉬 드방 르 씨네마 드쀠 시 죄르 !', '6시부터 영화관 앞에 있어!', 'depuis = ~부터', 'surprised'),
  ('B', 'Moi aussi ! Mais je ne te vois pas.', '무아 오씨 ! 메 즈 느 뜨 부아 빠.', '나도! 근데 너 안 보여.', 'je ne te vois pas = 너 안 보여', 'worried'),
  ('A', 'Je suis devant le cinéma Lumière.', '즈 쉬 드방 르 씨네마 뤼미에르.', '나 뤼미에르 영화관 앞이야.', '', 'neutral'),
  ('B', 'Lumière ? Moi, je suis devant le cinéma Soleil !', '뤼미에르 ? 무아, 즈 쉬 드방 르 씨네마 솔레이 !', '뤼미에르? 나는 솔레이 영화관 앞이야!', '', 'shout'),
  ('A', 'Bon… on fait celui de vingt et une heures ?', '봉… 옹 페 쓸뤼 드 뱅 떼 윈 외르 ?', '음… 21시 걸로 볼까?', 'vingt et une heures = 21시', 'amused'),
 ]),
 dict(id='tv_03', island='life', title='요일 필수 회화 · 미용실 예약', emoji='💇', twist_type='reveal',
  scene='A 가 미용실에 전화 대신 직접 와서 예약을 잡는다. 월요일·일요일은 쉬는 곳이 많다',
  where='동네 미용실', speakers={'A': '{name}', 'B': 'Coiffeuse'},
  goal='요일: lundi~dimanche, c\'est fermé·c\'est complet·prochain', expressions=["c'est fermé", "c'est complet", 'prochain'],
  turns=[
  ('A', 'Bonjour ! Je voudrais prendre rendez-vous.', '봉주르 ! 즈 부드레 프랑드르 랑데부.', '안녕하세요! 예약하고 싶어요.', 'prendre rendez-vous = 예약을 잡다', 'polite'),
  ('B', "Bien sûr. Le lundi, c'est fermé. Mardi ?", '비앙 쉬르. 르 랑디, 쎄 페르메. 마르디 ?', '물론이죠. 월요일은 쉬어요. 화요일은요?', "lundi = 월요일 · mardi = 화요일 · c'est fermé = 문 닫아요", 'polite'),
  ('A', "Le mardi, j'ai cours. Et mercredi ?", '르 마르디, 줴 꾸르. 에 메르크르디 ?', '화요일은 수업이 있어요. 수요일은요?', "j'ai cours = 수업이 있다 · mercredi = 수요일", 'neutral'),
  ('B', "Mercredi, c'est complet. Vendredi ?", '메르크르디, 쎄 꽁쁠레. 방드르디 ?', '수요일은 꽉 찼어요. 금요일은요?', "c'est complet = 다 찼어요 · vendredi = 금요일", 'polite'),
  ('A', "Le vendredi, j'ai sport. Et samedi ?", '르 방드르디, 줴 스뽀르. 에 삼디 ?', '금요일은 운동해요. 토요일은요?', 'samedi = 토요일', 'neutral'),
  ('B', "Samedi, c'est complet. Le dimanche, c'est fermé.", '삼디, 쎄 꽁쁠레. 르 디망슈, 쎄 페르메.', '토요일은 꽉 찼어요. 일요일은 쉬어요.', 'dimanche = 일요일', 'stiff'),
  ('A', 'Et jeudi ? Jeudi, je suis libre !', '에 죄디 ? 죄디, 즈 쉬 리브르 !', '목요일은요? 목요일엔 시간 돼요!', 'jeudi = 목요일 · libre = 시간이 비어 있는', 'excited'),
  ('B', 'Jeudi… Oui, à dix heures, ça va.', '죄디… 위, 아 디 죄르, 싸 바.', '목요일… 네, 10시 괜찮아요.', 'ça va = 괜찮아요', 'polite'),
  ('A', 'Parfait ! Jeudi prochain, à dix heures.', '빠르페 ! 죄디 프로샹, 아 디 죄르.', '좋아요! 다음 주 목요일 10시요.', 'prochain = 다음', 'cheerful'),
  ('B', "Prochain ? Mais aujourd'hui, c'est jeudi.", '프로샹 ? 메 오주르뒤, 쎄 죄디.', '다음 주요? 근데 오늘이 목요일이에요.', "aujourd'hui = 오늘", 'surprised'),
  ('A', "Ah bon ? On est jeudi aujourd'hui ?", '아 봉 ? 옹 네 죄디 오주르뒤 ?', '그래요? 오늘이 목요일이에요?', 'on est jeudi = 오늘은 목요일이다', 'flustered'),
  ('B', 'Oui. Et il est dix heures moins cinq.', '위. 에 일 레 디 죄르 무앵 생끄.', '네. 그리고 지금 10시 5분 전이에요.', 'moins cinq = 5분 전', 'amused'),
  ('A', 'Alors… je repasse dans cinq minutes ?', '알로르… 즈 르빠쓰 당 생 미뉘뜨 ?', '그럼… 5분 뒤에 다시 들를까요?', 'je repasse = 다시 들를게요', 'shy'),
  ('B', 'Mais non ! Asseyez-vous.', '메 농 ! 아쎄이에 부.', '아니에요! 앉으세요.', 'asseyez-vous = 앉으세요', 'cheerful'),
 ]),
 dict(id='tv_04', island='shop', title='돈 필수 회화 · 바게트 1유로 20', emoji='🥖', twist_type='chaos',
  scene='아침 빵집. 값은 「유로 + 상팀」으로 말하고, A 는 동전이 모자라 50유로 지폐를 꺼낸다',
  where='동네 빵집', speakers={'A': '{name}', 'B': 'Boulangère'},
  goal='돈: un euro vingt·centimes·pièce·ça fait·monnaie·billet', expressions=['ça fait', 'monnaie', 'centimes'],
  turns=[
  ('B', "Bonjour ! Qu'est-ce qu'il vous faut ?", '봉주르 ! 께스 낄 부 포 ?', '안녕하세요! 뭐 드릴까요?', "qu'est-ce qu'il vous faut = 뭐가 필요하세요", 'cheerful'),
  ('A', "Une baguette, s'il vous plaît. C'est combien ?", '윈 바게뜨, 씰 부 쁠레. 쎄 꽁비앵 ?', '바게트 하나 주세요. 얼마예요?', "c'est combien = 얼마예요", 'polite'),
  ('B', 'Un euro vingt.', '앙 뇌로 뱅.', '1유로 20이에요.', 'un euro vingt = 1.20유로', 'polite'),
  ('A', 'Un euro vingt… euros ?', '앙 뇌로 뱅… 외로 ?', '1유로 20… 유로요?', '', 'surprised'),
  ('B', 'Non ! Un euro et vingt centimes.', '농 ! 앙 뇌로 에 뱅 상띰.', '아니요! 1유로 20상팀이요.', '100 centimes = 1 euro', 'amused'),
  ('A', 'Ah, pardon. Et les croissants ?', '아, 빠르동. 에 레 크루아쌍 ?', '아, 죄송해요. 크루아상은요?', '', 'shy'),
  ('B', "C'est un euro trente pièce.", '쎄 땅 뇌로 트랑뜨 삐에스.', '개당 1유로 30이요.', 'pièce = 개당', 'polite'),
  ('A', 'Alors, une baguette et deux croissants.', '알로르, 윈 바게뜨 에 두 크루아쌍.', '그럼 바게트 하나랑 크루아상 두 개요.', '', 'cheerful'),
  ('B', 'Ça fait trois euros quatre-vingts.', '싸 페 트루아 죄로 꺄트르 뱅.', '3유로 80입니다.', 'ça fait = (합계가) ~예요 · 1.20 + 1.30 × 2', 'polite'),
  ('A', 'Voilà, trois euros… et trente centimes.', '부알라, 트루아 죄로… 에 트랑뜨 상띰.', '여기요. 3유로… 하고 30상팀.', '', 'neutral'),
  ('B', 'Il manque cinquante centimes, là.', '일 망끄 생깡뜨 상띰, 라.', '50상팀 모자라요.', 'il manque = 모자라다', 'stiff'),
  ('A', "Pas de monnaie… J'ai un billet de cinquante.", '빠 드 모네… 줴 앙 비예 드 생깡뜨.', '잔돈이 없어요… 50유로 지폐가 있어요.', 'la monnaie = 잔돈 · un billet = 지폐', 'worried'),
  ('B', 'Cinquante euros, pour trois euros quatre-vingts ?', '생깡뜨 외로, 뿌르 트루아 죄로 꺄트르 뱅 ?', '3유로 80에 50유로요?', '', 'annoyed'),
  ('A', 'Alors, des croissants pour quarante-six euros vingt !', '알로르, 데 크루아쌍 뿌르 꺄랑뜨 시 죄로 뱅 !', '그럼 46유로 20어치 크루아상 주세요!', '50 − 3.80 = 46.20 · 거스름돈만큼 더 산다', 'excited'),
 ]),
 dict(id='tv_05', island='life', title='큰 숫자 필수 회화 · 파리의 9제곱미터', emoji='🏠', twist_type='reveal',
  scene='파리에서 집을 구하는 A. 중개인이 아주 작은 원룸을 보여 주며 월세·보증금·매매가를 말한다',
  where='파리의 원룸', speakers={'A': '{name}', 'B': 'Agente'},
  goal='큰 숫자: huit cent cinquante·mille huit cent trente-cinq·quatre-vingt-dix mille·trois millions, le loyer·la caution', expressions=['le loyer', 'la caution', 'par mois'],
  turns=[
  ('B', 'Voici le studio. Neuf mètres carrés.', '부아씨 르 스뛰디오. 뇌프 메트르 꺄레.', '여기가 원룸이에요. 9제곱미터.', 'un studio = 원룸 · mètres carrés = 제곱미터', 'cheerful'),
  ('A', "C'est petit… C'est combien, le loyer ?", '쎄 쁘띠… 쎄 꽁비앵, 르 루아이에 ?', '작네요… 월세는 얼마예요?', 'le loyer = 월세', 'worried'),
  ('B', 'Huit cent cinquante euros par mois.', '위 쌍 생깡뜨 외로 빠르 무아.', '한 달에 850유로요.', 'huit cent cinquante = 850 · par mois = 한 달에', 'polite'),
  ('A', 'Huit cent cinquante euros ? Pour neuf mètres carrés ?', '위 쌍 생깡뜨 외로 ? 뿌르 뇌프 메트르 꺄레 ?', '850이요? 9제곱미터에?', '', 'surprised'),
  ('B', "C'est Paris ! Et la caution, c'est un mois.", '쎄 빠리 ! 에 라 꼬씨옹, 쎄 땅 무아.', '파리잖아요! 그리고 보증금은 한 달 치예요.', 'la caution = 보증금', 'stiff'),
  ('B', "Et les frais d'agence, c'est cent trente-cinq euros.", '에 레 프레 다장스, 쎄 쌍 트랑뜨 생끄 외로.', '그리고 중개 수수료가 135유로예요.', "les frais d'agence = 중개 수수료", 'polite'),
  ('A', 'Donc… mille huit cent trente-cinq euros !', '동끄… 밀 위 쌍 트랑뜨 생끄 외로 !', '그러니까… 1835유로!', '850 + 850 + 135 = 1835 · mille = 1000', 'shout'),
  ('B', 'Sinon, vous pouvez acheter : quatre-vingt-dix mille euros.', '씨농, 부 뿌베 아슈떼 : 꺄트르 뱅 디 밀 외로.', '아니면 사셔도 돼요. 9만 유로예요.', 'quatre-vingt-dix mille = 90 000', 'cheerful'),
  ('A', "Quatre-vingt-dix mille ! Et l'immeuble entier ?", '꺄트르 뱅 디 밀 ! 에 리뫼블 앙띠에 ?', '9만! 그럼 건물 전체는요?', "l'immeuble = 건물 · entier = 전체", 'surprised'),
  ('B', "Oh… à peu près trois millions d'euros.", '오… 아 뾔 프레 트루아 밀리옹 되로.', '음… 300만 유로쯤이요.', "trois millions = 300만 · à peu près = 대략", 'amused'),
  ('A', 'Trois millions… Et la cuisine, elle est où ?', '트루아 밀리옹… 에 라 뀌진, 엘 레 우 ?', '300만… 부엌은 어디 있어요?', 'la cuisine = 부엌', 'worried'),
  ('B', 'La cuisine ? Vous êtes dedans.', '라 뀌진 ? 부 제뜨 드당.', '부엌이요? 지금 그 안에 계세요.', 'dedans = 안에', 'polite'),
  ('A', 'Et la chambre ?', '에 라 샹브르 ?', '그럼 침실은요?', 'la chambre = 침실', 'flustered'),
  ('B', 'Aussi ! Bienvenue chez vous !', '오씨 ! 비앵브뉘 셰 부 !', '여기도요. 새집에 오신 걸 환영해요!', 'chez vous = 당신 집', 'cheerful'),
 ]),
]

for e in EPS:
    turns = [{'num': i, 'speaker': s, 'fr': fr, 'rd': rd, 'ko': ko, 'note': note, 'tags': [], 'emotion': em}
             for i, (s, fr, rd, ko, note, em) in enumerate(e.pop('turns'), 1)]
    d = {'id': e['id'], 'region': 'R1', 'island': e['island'], 'kind': 'long', 'title': e['title'], 'emoji': e['emoji'],
         'scene': e['scene'], 'where': e['where'], 'speakers': e['speakers'], 'register': 'casual' if e['id'] in ('tv_01', 'tv_02') else 'polite',
         'twist': len(turns), 'twist_type': e['twist_type'], 'flags': [], 'purpose': ['daily'], 'domain': ['basics'],
         'goal': e['goal'], 'expressions': e['expressions'], 'series': SERIES, 'turns': turns}
    p = ROOT / f"assets/data/dialogues/R1/{e['island']}/{e['id']}.json"
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(p.relative_to(ROOT), len(turns))
