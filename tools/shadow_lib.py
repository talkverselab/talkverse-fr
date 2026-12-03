"""섀도잉 회화 공통: 빈도 순위·원형 잡기(tools/cliff_fr.py 와 같은 방식). ~/.venvs/fr/bin/python 으로 돌린다(spaCy fr_core_news_sm)."""
import csv, re
from pathlib import Path
R = Path(__file__).resolve().parents[1]
INTJ = {'oh', 'ah', 'hein', 'ben', 'eh', 'hé', 'euh', 'chut', 'aïe', 'hélas'}
ROWS = [r for r in csv.DictReader(open(R / 'data/cliff/fr_lemma_freq.csv', encoding='utf-8')) if r['word'] not in INTJ]
RANK = {r['word']: i + 1 for i, r in enumerate(ROWS)}
END = {'L0': 39, 'L1': 198, 'L2': 718, 'L3': 932}
START = {'L1': 40, 'L2': 199, 'L3': 719}
FIX = {'ça': 'cela', 'ca': 'cela', "c'": 'ce', "j'": 'je', "l'": 'le', "d'": 'de', "n'": 'ne', "m'": 'me', "t'": 'te', "s'": 'se', "qu'": 'que',
       'du': 'de', 'des': 'un', 'les': 'le', 'la': 'le', 'une': 'un', 'ma': 'mon', 'mes': 'mon', 'ta': 'ton', 'tes': 'ton', 'sa': 'son', 'ses': 'son',
       'nos': 'notre', 'vos': 'votre', 'aux': 'au', 'elle': 'il', 'elles': 'il', 'ils': 'il', 'cette': 'ce', 'ces': 'ce', 'cet': 'ce', "t'es": 'être'}
# spaCy 작은 모형이 원형을 못 잡는 흔한 활용형(2026-12-03 작성 묶음 보고)
FORMS = {'as': 'avoir', 'ai': 'avoir', 'a': 'avoir', 'ont': 'avoir', 'avez': 'avoir', 'avons': 'avoir', 'es': 'être', 'est': 'être', 'suis': 'être', 'sont': 'être', 'êtes': 'être',
         'peux': 'pouvoir', 'peut': 'pouvoir', 'veux': 'vouloir', 'veut': 'vouloir', 'dois': 'devoir', 'doit': 'devoir', 'sais': 'savoir', 'sait': 'savoir',
         'vais': 'aller', 'vas': 'aller', 'va': 'aller', 'vont': 'aller', 'allez': 'aller', 'fais': 'faire', 'fait': 'faire', 'font': 'faire', 'faites': 'faire',
         'prends': 'prendre', 'prend': 'prendre', 'pris': 'prendre', 'comprends': 'comprendre', 'comprend': 'comprendre', 'compris': 'comprendre', 'apprends': 'apprendre',
         'viens': 'venir', 'vient': 'venir', 'venu': 'venir', 'venue': 'venir', 'tiens': 'tenir', 'tient': 'tenir', 'pars': 'partir', 'part': 'partir', 'parti': 'partir', 'partie': 'partir',
         'sors': 'sortir', 'sort': 'sortir', 'dors': 'dormir', 'dort': 'dormir', 'dis': 'dire', 'dit': 'dire', 'dites': 'dire', 'vois': 'voir', 'voit': 'voir', 'vu': 'voir',
         'crois': 'croire', 'croit': 'croire', 'mets': 'mettre', 'met': 'mettre', 'mis': 'mettre', 'attends': 'attendre', 'attend': 'attendre', 'entends': 'entendre',
         'réponds': 'répondre', 'perds': 'perdre', 'perdu': 'perdre', 'connais': 'connaître', 'connaît': 'connaître', 'lis': 'lire', 'lit': 'lire', 'écris': 'écrire',
         'bois': 'boire', 'boit': 'boire', 'reçois': 'recevoir', 'sens': 'sentir', 'sent': 'sentir', 'ouvre': 'ouvrir', 'ouvert': 'ouvrir', 'eu': 'avoir', 'tu': 'tu', 'pu': 'pouvoir', 'parce': 'parce que', 'œil': 'oeil', 'yeux': 'oeil', 'cœur': 'coeur', 'sœur': 'soeur', 'rends': 'rendre', 'rend': 'rendre', 'rendu': 'rendre', 'reviens': 'revenir', 'revient': 'revenir', 'fini': 'finir', 'finis': 'finir', 'finit': 'finir', 'tues': 'tuer', 'tue': 'tuer', 'arrête': 'arrêter', 'arrêtes': 'arrêter', 'essaie': 'essayer', 'essaies': 'essayer', 'dieu': 'dieu',
         'belle': 'beau', 'bel': 'beau', 'nouvelle': 'nouveau', 'nouvel': 'nouveau', 'vieille': 'vieux', 'folle': 'fou', 'bonne': 'bon', 'gentille': 'gentil', 'toute': 'tout', 'tous': 'tout', 'toutes': 'tout'}


def guess(w):
    """끝을 떼어 원형 후보를 만든다(여성·복수, -er 동사). 순위표에 있는 것만 쓰인다."""
    c = []
    for end in ('ent', 'ons', 'ez', 'es', 'e', 'é', 'ée', 'és', 'ées', 'ais', 'ait'):   # 동사 후보 먼저(Regarde → regarder, regard 아님)
        if w.endswith(end): c += [w[:-len(end)] + 'er', w[:-len(end)] + 'ir', w[:-len(end)] + 're']
    for end in ('es', 'e', 's', 'x'):
        if w.endswith(end): c.append(w[:-len(end)])
    return c


_nlp = None


def toks(s):
    """문장 → [(글자, 순위 0=표에 없음)] — 구두점·숫자·고유명사·{name} 제외."""
    global _nlp
    if _nlp is None:
        import spacy
        _nlp = spacy.load('fr_core_news_sm')
    out = []
    for x in _nlp(re.sub(r'\{name\}', '', s).replace('’', "'")):
        if x.is_punct or x.is_space or x.is_digit or not re.search(r'[a-zà-ÿœ]', x.lower_):
            continue
        w = x.lower_.lstrip('-')
        if w in ('là', 'ci', 'ce', 't') and x.lower_.startswith('-'):   # celle-là 의 조각
            continue
        if w in INTJ:                      # 감탄사는 순위표에서 뺐지만 구어에 쓰는 말 — 아는 낱말(1위)로 친다
            out.append((w, 1)); continue
        noun = [w] if x.pos_ == 'NOUN' and w in RANK and w not in ('est', 'a', 'as', 'es', 'suis', 'fait', 'dit', 'vu', 'pu', 'tu') else []   # 명사로 쓰인 lit·bois·part·sens·partie 는 동사 활용형으로 보지 않는다
        cands = noun + [FORMS.get(w), x.lemma_.lower(), FIX.get(w), w, FIX.get(x.lemma_.lower())] + guess(w)
        k = next((RANK[c] for c in cands if c and c in RANK), 0)
        if x.pos_ == 'PROPN' and not (k and (x.is_sent_start or x.text.islower() or w in FORMS)):   # 문장 첫 낱말이 고유명사로 잘못 잡히는 것은 살린다
            continue
        out.append((x.lower_, k))
    return out
