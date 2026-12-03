#!/usr/bin/env python3
"""섀도잉 회화 한 편씩을 GB10 의 젬마에 보내 줄마다 바꿔 말한 문장 2개를 받는다(uk 공지 2026-12-03).
  python3 tools/shadow_para.py [편id...]     없으면 data/review/shadow/L*/ 의 편 중 아직 안 받은 것 전부. 결과 data/review/shadow/para_raw/<id>.json
한 번에 한 편만(전 세션이 한 줄로 선다) · 제한 30분 · 실패하면 5분 뒤 다시(편당 3회까지). 서버 설정·모델은 건드리지 않는다. 검토는 따로(Claude)."""
import glob, json, os, re, sys, time, urllib.request
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
URL = 'http://100.84.94.23:11434/api/chat'; OUT = f'{R}/data/review/shadow/para_raw'
os.makedirs(OUT, exist_ok=True)
log = lambda *a: print(time.strftime('%H:%M:%S'), *a, flush=True)
LV = {'L1': 'débutant (A1) : mots très fréquents, phrases courtes, présent, passé composé, futur proche',
      'L2': 'élémentaire (A2) : mots fréquents, phrases simples',
      'L3': 'intermédiaire (A2-B1) : vocabulaire courant'}


def ask(d):
    lines = '\n'.join(f"{t['num']}. {d['speakers'][t['speaker']].replace('{name}', 'Alex')} : {t['fr'].replace('{name}', 'Alex')}" for t in d['turns'])
    p = (f"Voici un dialogue en français parlé pour des apprenants de niveau {LV[d['level']]}.\n"
         f"Situation : {d.get('where', '')}. Registre : {'vouvoiement' if d.get('register') == 'polite' else 'voir chaque réplique (tu ou vous)'}.\n\n{lines}\n\n"
         "Pour CHAQUE réplique, écris 2 reformulations différentes : même sens, même registre (tu reste tu, vous reste vous), même ton, "
         "même niveau de vocabulaire (aussi simple que l'original), français parlé naturel, longueur proche. Ne change pas les prénoms. Pas de chiffres, pas de parenthèses.\n"
         + (("Expressions à garder telles quelles dans la réplique indiquée (reformule le reste) : " + ' ; '.join(f"{k['turn']} → « {k['fr']} »" for k in d.get('keys', [])) + ".\n") if d.get('keys') else '') +
         'Réponds uniquement en JSON, sans commentaire : {"1": ["…", "…"], "2": ["…", "…"], …} avec une clé par numéro de réplique.')
    body = json.dumps({'model': 'gemma4:31b-it-qat', 'stream': False, 'think': False, 'options': {'temperature': 0.7, 'num_ctx': 4096},
                       'messages': [{'role': 'user', 'content': p}]}).encode()
    r = urllib.request.urlopen(urllib.request.Request(URL, body, {'Content-Type': 'application/json'}), timeout=1800)
    txt = json.load(r)['message']['content']
    m = re.search(r'\{.*\}', txt, re.S)
    J = json.loads(m.group(0))
    out = {}
    for t in d['turns']:
        v = J.get(str(t['num']))
        if not (isinstance(v, list) and len(v) >= 2 and all(isinstance(x, str) and x.strip() for x in v[:2])):
            raise ValueError(f"턴 {t['num']} 변형 없음")
        out[str(t['num'])] = [x.strip() for x in v[:2]]
    return out


ids = sys.argv[1:]
files = sorted(glob.glob(f'{R}/data/review/shadow/L[123]/*.json'))
files = [f for f in files if (os.path.basename(f)[:-5] in ids if ids else True) and not os.path.exists(f'{OUT}/{os.path.basename(f)}')]
log('보낼 편', len(files))
for f in files:
    if os.path.exists(f'{R}/data/review/shadow/STOP'):   # 차례를 넘길 때: touch data/review/shadow/STOP — 보내 둔 편만 받고 멈춘다
        log('STOP 파일 — 멈춤'); break
    d = json.load(open(f, encoding='utf-8'))
    for n in range(3):
        t0 = time.time()
        try:
            out = ask(d)
            json.dump({'id': d['id'], 'model': 'gemma4:31b-it-qat', 'para': out}, open(f"{OUT}/{d['id']}.json", 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            log(d['id'], '받음', int(time.time() - t0), '초'); break
        except Exception as e:
            log(d['id'], '실패', n + 1, str(e)[:150])
            if n < 2:
                time.sleep(300)
log('끝')
