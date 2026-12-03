#!/usr/bin/env python3
"""「프랑스어 절벽구간과 진행률」 페이지 — 베트남어 페이지(vi tools/review/progress_vi.py)와 같은 차례·표·그래프.
  ~/.venvs/fr/bin/python tools/cliff_fr.py /tmp/x.json && python3 tools/progress_fr.py /tmp/x.json out.html
구간은 사용자 확정(2026-12-02 fr 창 「확정」) — PICK 안(원형 상위 2,500개 · 60·70·80%): 30·39·198·718·932·1,238."""
import csv, json, sys, html, datetime
from pathlib import Path
R = Path(__file__).resolve().parents[1]; e = html.escape
D = json.load(open(sys.argv[1], encoding='utf-8'))
PICK = 'p2500'
M = {m['key']: m for m in D['modes']}[PICK]; E_ = M['ends']; N = M['n']; TOT = M['total']; F = D['f']; W = D['words']
END = E_['L4']
LV = ['L0', 'L1', 'L2', 'L3', 'L4']; col = {'L0': 'c0', 'L1': 'c2', 'L2': 'c3', 'L3': 'c5', 'L4': 'c6', '밖': 'c4'}
RNG = {'L0': (1, E_['L0']), 'L1': (E_['L0'] + 1, E_['L1']), 'L2': (E_['L1'] + 1, E_['L2']), 'L3': (E_['L2'] + 1, E_['L3']), 'L4': (E_['L3'] + 1, END)}
HID = {'putain', 'merde', 'foutre', 'con', 'conne', 'connard', 'connasse', 'cul', 'bordel', 'pute', 'chier', 'salope', 'enculé', 'niquer', 'bite', 'couille', 'branler', 'pédé', 'enfoiré', 'bâtard', 'emmerder', 'chiant', 'gueule'}
EXC = {i + 1: '비속어로 제외' for i, w in enumerate(W) if w[0] in HID}
EXC.update({i + 1: '음향 자막으로 제외' for i, w in enumerate(W) if w[0] == 'musique'})
lvl = lambda k: next((l for l in LV if RNG[l][0] <= k <= RNG[l][1]), '밖')
nf = lambda n: f'{n:,}'

# 옛 회화 분류(베트남어와 같은 기준): 낱말의 90% 이상을 알고, 그 레벨 밖 낱말이 4종류 이하이며,
# 그 레벨 구간의 낱말을 L2 는 3종류·L3 는 4종류 이상 쓰는 가장 낮은 레벨. 없으면 L4.
def place(tok):
    for l, need in (('L1', 0), ('L2', 3), ('L3', 4)):
        a, b = RNG[l]
        if (sum(0 < k <= b for k in tok) / len(tok) >= .9 and len({k for k in tok if not 0 < k <= b}) <= 4
                and len({k for k in tok if a <= k <= b}) >= need): return l
    return 'L4'
eps = [(place(x['tok']), x) for x in D['eps']]
cnt = {l: sum(1 for a, _ in eps if a == l) for l in LV}
seen = {l: {k for a, x in eps if a == l for k in x['tok'] if k} for l in LV}; seen['L0'] = set(D['l0ranks'])
allseen = set().union(*seen.values()); cum = set(); WS = {}
for l in LV:
    a, b = RNG[l]; learn = [k for k in range(a, b + 1) if k not in EXC]; cum |= seen[l]
    WS[l] = dict(learn=len(learn), ex=b - a + 1 - len(learn), upto=sum(k in cum for k in learn), any=sum(k in allseen for k in learn))
GOAL = {'L0': ('화자들이 가장 많이 쓰는 문장', '자주 쓰는 문장', None), 'L1': ('챗으로 갈 수 있는 교두보', '짧은 채팅(8줄)', 40), 'L2': ('친구를 만들 수 있는 교두보', '연애 위주의 긴 채팅·대화(8~12줄)', 60),
        'L3': ('일상 회화 가능', '장면 회화(12~16줄)', 40), 'L4': ('원하는 분야의 이야기 가능', '다섯 주제로 나눔', None)}
PCT = 95
NEW = {'L1': (40, 0, 0), 'L2': (60, 0, 0), 'L3': (40, 0, 0)}   # 쓴 편, 리뷰 끝, 앱에 넣음
meter = lambda a, b, c: f'<div class="mt"><span class="{c}" style="width:{(a / b * 100 if b else 0):.0f}%"></span></div><span class="mv">{a}/{b} · {(a / b * 100 if b else 0):.0f}%</span>'
L0TXT = f'문장 {D["l0n"]}개'
def drow(l):
    g = GOAL[l]
    if l == 'L0': return f'<tr><th><span class="dot c0"></span>L0</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>{L0TXT}</td><td class="m">—</td><td class="tx">앱에 넣음 · 녹음 430/438조각(나머지는 기기 음성)</td></tr>'
    goal = meter(NEW[l][0], g[2], col[l]) + '<span class="sub">밑글 · 앱에는 아직</span>' if g[2] else '—'
    return f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>{cnt[l]}편<span class="sub">앱에 든 것</span></td><td class="m">{goal}</td><td class="tx">옛 회화 65편 녹음 끝</td></tr>'
dn = lambda l: L0TXT if l == 'L0' else f'{cnt[l]}편'
def plan(l):
    if l == 'L0': return L0TXT
    if not GOAL[l][2]: return f'{cnt[l]}편<span class="sub">그대로</span>'
    return f'{cnt[l] + GOAL[l][2]}편<span class="sub">옛 {cnt[l]} + 새 {GOAL[l][2]}</span>'
def wrow(l):
    w = WS[l]; goal = round(w['learn'] * PCT / 100); left = max(goal - w['upto'], 0)
    if l == 'L4':
        return (f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td>{dn(l)}</td><td>{plan(l)}</td><td>{nf(w["learn"])}</td><td>{w["ex"]}</td><td>—</td>'
                f'<td class="m"><span class="mv">{w["upto"]}개 · 목표 없음</span></td><td>—</td><td class="m">{meter(w["any"], w["learn"], col[l])}</td></tr>')
    return (f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td>{dn(l)}</td><td>{plan(l)}</td><td>{nf(w["learn"])}</td><td>{w["ex"]}</td><td>{nf(goal)}</td>'
            f'<td class="m">{meter(w["upto"], goal, col[l])}</td><td>{nf(left)}</td><td class="m">{meter(w["any"], w["learn"], col[l])}</td></tr>')

rows = [r for r in M['rows'] if r['level'] != '밖']; rest = 100 - rows[-1]['cum']
bars = ('<div class="bars" style="margin-top:6px"><span class="lab">낱말 수</span><div class="bar">' + ''.join(f'<span class="{col[r["level"]]}" style="flex:{r["words"]}" title="{r["level"]}"></span>' for r in rows)
        + '</div><span class="lab">덮는 몫</span><div class="bar">' + ''.join(f'<span class="{col[r["level"]]}" style="flex:{r["share"]}" title="{r["level"]}"><b>{r["level"]}</b></span>' for r in rows) + f'<span class="rest" style="flex:{rest:.1f}"></span></div></div>')
ctab = ''.join(f'<tr><th><span class="dot {col[r["level"]]}"></span>{r["level"]}</th><td>{nf(r["from"])}~{nf(r["to"])}위</td><td>{nf(r["words"])}</td><td>{r["share"]}%p</td><td>{r["cum"]}%</td><td>{r["per100"]}</td><td class="grp">{r["known"]}%</td></tr>' for r in rows)
out_ = next((r for r in M['rows'] if r['level'] == '밖'), None)
if out_: ctab += f'<tr><th><span class="dot c4"></span>학습범위 제외</th><td>{nf(out_["from"])}~{nf(out_["to"])}위</td><td>{nf(out_["words"])}</td><td>{out_["share"]}%p</td><td>{out_["cum"]}%</td><td>{out_["per100"]}</td><td class="grp">{out_["known"]}%</td></tr>'
cmp_ = ''.join('<tr' + (' class="sel"' if m['key'] == PICK else '') + f'><th>{e(m["label"])}{"<span class=sub>확정한 안</span>" if m["key"] == PICK else ""}</th>'
               + ''.join(f'<td>{nf(m["ends"][k]) if m["ends"][k] else "—"}</td>' for k in ('L0', 'L1', 'L2', 'L3', 'L4')) + '</tr>' for m in D['modes'])
fq = lambda a, b: f'{nf(F[a - 1])}~{nf(F[b - 1])}번'
FEAT = [
    ('L0', 'c0', '말의 뼈대', f'관사·대명사·부정·전치사와 être · avoir · aller · faire · pouvoir · dire, 묻는 말 qui, 바라고 아는 말 vouloir · savoir, 대답 non · bien · si. 문장마다 나오는 말이고 「자주 쓰는 문장」으로 배웁니다. 낱말 하나가 {fq(1, E_["L0"])} 나옵니다.', 'le · de · je · ce · être · pas · avoir · tu · aller · faire · qui · vouloir · savoir'),
    ('L1', 'c2', '기본 동사·형용사', f'날마다 쓰는 동사와 가족·시간·수, 묻는 말(où · quand · comment), 맞장구(voilà · ok · désolé). {fq(E_["L0"] + 1, E_["L1"])}.', 'parler · prendre · penser · regarder · petit · vie · mère · famille · musique · essayer'),
    ('L2', 'c3', '생활 낱말', f'집·일·돈·몸·마음을 말하는 낱말과 구어 표현, 날·주·모임. {fq(E_["L1"] + 1, E_["L2"])}.', 'dormir · semaine · chef · préparer · fête · prix · soirée · journal · surprise · détester'),
    ('L3', 'c5', '장면 낱말', f'직업·사건·성격·감정을 말하는 낱말과 장면마다 다른 물건 이름. {fq(E_["L2"] + 1, E_["L3"])}이라 한 편에 한두 번만 나옵니다.', 'cuisine · radio · chanson · professeur · voisin · colère · métier · fumer · chanter · traverser'),
    ('L4', 'c6', '분야 낱말', f'여행·집·몸·일 같은 분야에 들어가야 쓰는 낱말. {fq(E_["L3"] + 1, END)}뿐이라 순위가 우연에 가깝습니다.', 'habiter · étranger · montagne · bouteille · gare · week-end · repas · invité · réparer · rassurer'),
]
frow = ''.join(f'<tr><th><span class="dot {c}"></span>{n}</th><td class="tx"><b>{t}</b></td><td class="tx">{d}</td><td class="tx" lang="fr">{x}</td></tr>' for n, c, t, d, x in FEAT)

XM = N   # 그래프 가로축 — vi 는 3,000 낱말까지, fr 빈도표는 2,500개까지라 거기까지
def chart(x0, cuts, cols, lab):
    base = sum(F[x0:N]); cumv = []; t_ = 0
    for x in F[x0:XM]: t_ += x; cumv.append(t_ / base * 100)
    Wd, H, l, r, t, b = 720, 300, 44, 14, 16, 34; pw = Wd - l - r; ph = H - t - b
    X = lambda rk: l + (rk - x0) / (XM - x0) * pw; Y = lambda p: t + ph - p / 100 * ph
    o = f'<svg viewBox="0 0 {Wd} {H}" role="img" aria-label="{lab}">'
    for p in (0, 20, 40, 60, 80, 100): o += f'<line x1="{l}" x2="{Wd - r}" y1="{Y(p):.1f}" y2="{Y(p):.1f}" class="g"/><text x="{l - 6}" y="{Y(p) + 4:.1f}" class="ax" text-anchor="end">{p}%</text>'
    prev = x0
    for i, c in enumerate(cuts + [XM]):
        pts = [(X(prev), Y(0))] + [(X(k), Y(cumv[k - x0 - 1] if k > x0 else 0)) for k in range(prev, c + 1, 2)] + [(X(c), Y(cumv[c - x0 - 1])), (X(c), Y(0))]
        o += f'<polygon points="{" ".join(f"{a:.1f},{q:.1f}" for a, q in pts)}" fill="var(--{cols[i]})" opacity=".8"/>'
        if i < len(cuts):
            yy = Y(cumv[c - x0 - 1]); anchor = 'end' if X(c) > Wd - 90 else 'middle'
            o += f'<line x1="{X(c):.1f}" x2="{X(c):.1f}" y1="{yy - 22 - (i % 2) * 12:.1f}" y2="{Y(0):.1f}" class="cut"/><text x="{X(c):.1f}" y="{max(yy - 26 - (i % 2) * 12, 10):.1f}" class="ax" text-anchor="{anchor}">{nf(c)}위 · {cumv[c - x0 - 1]:.0f}%</text>'
        prev = c
    if cuts and cuts[-1] == END and XM > END:
        o += f'<text x="{(X(END) + X(XM)) / 2:.1f}" y="{Y(0) - 8:.1f}" class="ax" text-anchor="middle">학습범위 제외</text>'
    o += f'<polyline points="{" ".join(f"{X(k):.1f},{Y(cumv[k - x0 - 1]):.1f}" for k in range(x0 + 1, XM + 1, 3))}" fill="none" stroke="var(--fg)" stroke-width="1.6"/>'
    for xt in (x0 + 1, 1000, 2000, XM):
        if xt > x0: o += f'<text x="{X(xt):.1f}" y="{H - 12}" class="ax" text-anchor="middle">{nf(xt)}위</text>'
    return o + '</svg>'
legend = '<div class="leg">' + ''.join(f'<span><span class="dot {col[k]}"></span>{k if k != "밖" else "학습범위 제외"}</span>' for k in ['L0', 'L1', 'L2', 'L3', 'L4', '밖']) + '</div>'
g1 = chart(0, [E_['L0']], ['c0', 'c4'], 'L0 포함'); g2 = chart(E_['L0'], [E_['L1']], ['c2', 'c4'], 'L0 제외'); g3 = chart(E_['L1'], [E_['L2'], E_['L3'], END], ['c3', 'c5', 'c6', 'c4'], 'L0·L1 제외')

def tiles(a, b):
    o = ''
    for k in range(a, b + 1):
        w = W[k - 1]; x = EXC.get(k)
        o += f'<li{" class=x" if x else ""}><span class="rk">{k}</span><span class="vi" lang="fr">{e(w[0])}</span><span class="ko">{e(x or w[1])}</span></li>'
    return o
GR = [(l, *RNG[l]) for l in LV]
lists = ''.join(f'<details class="lv"><summary><span class="dot {col[n]}"></span><b>{n}</b><span class="sm">{nf(a)}~{nf(b)}위 · 학습 {nf(sum(1 for k in range(a, b + 1) if k not in EXC))}개</span></summary><ul class="tiles">{tiles(a, b)}</ul></details>' for n, a, b in GR)
lists += f'<details class="lv"><summary><span class="dot c4"></span><b>학습범위 제외</b><span class="sm">{nf(END + 1)}~{nf(len(W))}위 · {nf(len(W) - END)}개</span></summary><ul class="tiles">{tiles(END + 1, len(W))}</ul></details>'
nex = sum(1 for k in EXC if k <= END)
# 새 회화 리뷰 진행(사용자 12-02 저녁). 리뷰 페이지가 생기면 REVIEW 에 (이름, 주소)를 넣고 숫자를 채운다.
REVIEW = []
link = ' · '.join(f'<a href="{e(u)}">{e(n)}</a>' for n, u in REVIEW) if REVIEW else f'없음 — 밑글 {sum(v[0] for v in NEW.values())}편'
rrows = ''.join(f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td>{NEW[l][0]} / {GOAL[l][2]}</td><td>{NEW[l][1]}</td><td>{NEW[l][2]}</td><td class="tx">{link}</td></tr>' for l in ('L1', 'L2', 'L3'))
BUND = [(f'L0 자주 쓰는 문장 {D["l0n"]}개', 'L0', D['l0n'], 'c3', '앱에 넣음 · 리뷰 없음', '사용자 방침(12-02) — 리뷰 없이 바로 게시, 세션이 한 번 훑어 고침. 녹음은 12-03 새벽 묶음'),
        ('새 회화 밑글(절벽구간 낱말에 맞춰 새로 쓴 것)', 'L1~L3', 140, 'c4', '앱에 넣음 · 밑글 확정 140/140', '따라 말하기용 두 사람 장면. 밑글이 곧 본문(사용자 12-03 밤) — 한 번 더 읽어 어색한 줄만 고침. 12-03 밤 앱과 서버에 넣음(음성은 기기 음성)'),
        ('옛 회화 65편', 'L1~L4', 65, 'c4', '앱에 있음 · 이번 리뷰 대상 아님', '11월에 다시 쓰고 음성까지 끝난 편 · 쓸 만한 편만 L1~L3 에 남기고 나머지는 L4')]
brows = ''.join(f'<tr><th>{e(a)}</th><td>{l}</td><td>{n}</td><td class="tx"><span class="dot {c}"></span>{e(s)}</td><td class="tx">{e(m)}</td></tr>' for a, l, n, c, s, m in BUND)
REVIEW_LEAD = '새 회화는 밑글 140편을 모두 확정했습니다(밑글 확정 140/140). 리뷰 페이지는 아직 없습니다 — 사용자가 볼 때가 되면 편마다 판정·메모 칸이 있는 리뷰 페이지를 만들어 여기에 링크합니다.' if not REVIEW else '리뷰 페이지: ' + link


# 지금 상태(2026-12-03 저녁) — 수치가 바뀌면 여기를 고친다. 공개 페이지 규칙: 도구·자료 이름을 쓰지 않는다.
DRAFT = {'L1': (158, 159), 'L2': (511, 520), 'L3': (211, 214)}   # 새 회화 밑글에 나온 구간 낱말 / 구간 낱말(제외 포함)
# 맨 위 두 줄(사용자 12-03 밤) — 바뀔 때마다 고쳐 다시 올린다
TOP_CONV = '다 씀 140편 (L1 40 · L2 60 · L3 40) — 앱과 서버에 넣음'
TOP_BUILD = 'Android 47 끝 — <a href="https://apps.talkverse.uk/DnBeJ/947">apps.talkverse.uk/DnBeJ/947</a> · iOS 2612032012 끝 — TestFlight'
STAT = [
    ('① 구간별 낱말', ' · '.join(f'{l} {nf(RNG[l][1] - RNG[l][0] + 1)}' for l in LV) + f' = {nf(END)}개', '새 회화 확정본이 덮는 구간 낱말: ' + ' · '.join(f'{l} {a}/{b}({round(100 * a / b)}%)' for l, (a, b) in DRAFT.items()) + '. 못 넣은 것은 거의 비속어(「제외」로 표시)'),
    ('② 회화 편 수', '앱에 205편 — 새 회화 140편(L1 40 · L2 60 · L3 40) + 옛 회화 65편', '새 회화는 밑글 확정 140/140 을 앱과 서버에 넣음(12-03 밤). 주제 여덟(만남 · 친구 · 사랑 · 생활 · 쇼핑 · 취미 · 여행 · 일). 홈의 단계별 코스에는 아직 옛 회화만 들어 있음'),
    ('③ 무료 범위 · 화면 목록', '화면 91개 — 무료 42 · 이용권 49', '지금은 옛 규칙(1단계 회화 무료 · 언어감각 S5 까지). 새 규칙(L0 전부 · L1 절반 · L2~L4 다섯 편씩)은 새 회화를 앱에 넣을 때 구간 끝값과 함께 바꿈'),
    ('④ 화면 언어', '화면 문구: 한국어 + 20개 언어(문구 936개 중 언어마다 779~811개)', '13개 언어는 새로 옮긴 판, 7개(크메르 · 라오 · 힌디 · 우즈베크 · 카자흐 · 몽골 · 베트남)는 앞선 판 — 다시 옮기기는 멈춤. 비운 것은 한글 독음과 개발용 기록. 학습 자료 뜻풀이 번역은 시작 전'),
    ('⑤ 음성', '녹음 있는 줄 1,770(옛 회화 65편 1,340 · L0 문장 430)', '새 회화 140편과 언어감각 예문은 기기 음성으로 나옴. 나중에 한 번에 녹음할 줄로 표시해 둠: 새 회화 2,619조각 + 언어감각 예문 252조각'),
    ('⑥ 낱말 그림', '서버에 1,966장', '학습 낱말 1,238개와 하나씩 맞춰 본 수는 아직 세지 않음. L0 문장 그림은 없음(사용자 지시 전까지 안 그림)'),
    ('⑦ 마지막 빌드', 'Android 빌드 47 (12월 3일) · iOS 2612032012 끝 — TestFlight', '새 회화 140편 · 화면 언어 · L0 문장 과정 · 달성률이 들어간 판. 설치는 맨 위 「빌드」 줄의 주소'),
]
srows = ''.join(f'<tr><th>{e(a)}</th><td class="tx">{e(b)}</td><td class="tx">{e(c)}</td></tr>' for a, b, c in STAT)
TODO = ['한글 독음(꾸아 · 빠를레)을 화면 언어가 한국어가 아닐 때 숨길지', '새 회화는 앱에 넣었음 — 구간 끝값 · L0~L4 이름 · 무료 범위 · 홈 코스 순서는 아직 옛 값(따로 바꿔야 함)', '회화 주제 묶음 표와 부록(악센트 자판 연습)을 넣을지', '기기에서 볼 것 — 화면 언어 고르기 · 달성률 탭 · 새 회화 기기 음성']
trows = ''.join(f'<li>{e(x)}</li>' for x in TODO)
now = datetime.datetime.now().strftime('%Y년 %-m월 %-d일 %H:%M')
style = open(R / 'data/cliff/page_style.html', encoding='utf-8').read()
page = f'''<!DOCTYPE html>
<html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><title>프랑스어 절벽구간과 진행률</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;800&family=Noto+Sans+KR:wght@400;500;700;900&display=swap">
{style}</head><body><main>
<header><h1>프랑스어 절벽구간과 진행률</h1>
<p class="mut">{now} 기준입니다. 확정한 절벽구간 다섯 단계(L0 1~{E_["L0"]}위 · L1 ~{E_["L1"]} · L2 ~{E_["L2"]} · L3 ~{E_["L3"]} · L4 ~{nf(END)}위, 원형 낱말 단위)로 회화와 낱말이 어디까지 됐는지 정리했고, 아래쪽에 구간을 끊은 방법과 그래프, 낱말 목록을 붙였습니다. 앱의 회화는 새 회화 140편과 옛 회화 65편입니다.</p>
<div class="tw" style="margin-top:12px"><table><tbody><tr><th>회화</th><td class="tx">{e(TOP_CONV)}</td></tr><tr><th>빌드</th><td class="tx">{TOP_BUILD}</td></tr></tbody></table></div></header>
<section><h2>지금 상태</h2>
<div class="tw"><table><thead><tr><th>항목</th><th style="text-align:left">수치</th><th style="text-align:left">설명</th></tr></thead><tbody>{srows}</tbody></table></div>
<h2 style="margin-top:22px">사용자가 정할 것</h2><ul class="mut" style="margin:8px 0 0 18px;line-height:1.7">{trows}</ul></section>
<section><h2>레벨의 뜻과 회화 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">뜻</th><th style="text-align:left">형식</th><th>지금 있는 것</th><th style="text-align:left">새로 쓰는 회화 / 목표</th><th style="text-align:left">음성</th></tr></thead><tbody>{''.join(drow(l) for l in LV)}</tbody></table></div>
<p class="mut" style="margin-top:10px">옛 회화 65편은 장면을 먼저 정하고 쓴 것입니다. 대부분 L4에 두고, 쓸 만한 편만 L1~L3에 남겼습니다. 낱말의 90% 이상을 알고 그 레벨 밖 낱말이 4종류 이하이면서, 그 레벨 구간의 낱말을 L2는 3종류 이상, L3는 4종류 이상 쓰는 편입니다. L1~L3는 절벽구간 낱말에 맞춰 새로 씁니다. 목표 편 수(L1 40 · L2 60 · L3 40)는 기준일 뿐입니다. 새 회화는 밑글 140편을 썼고 앱에는 아직 넣지 않았습니다.</p></section>
<section><h2>레벨별 낱말 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th>회화 편 수(지금)</th><th>회화 편 수(예정)</th><th>학습 낱말</th><th>제외</th><th>목표(95%)</th><th style="text-align:left">그 레벨까지 배우면서 만나는 낱말 / 목표</th><th>더 넣을 낱말</th><th style="text-align:left">전체 회화 어디에든 나오는 낱말</th></tr></thead><tbody>{''.join(wrow(l) for l in LV)}</tbody></table></div>
<p class="mut" style="margin-top:10px">「그 레벨까지 배우면서 만나는 낱말」은 이런 뜻입니다. 예를 들어 L1 줄은, L0 문장과 L1 회화를 모두 공부한 사람이 L1 낱말 {WS["L1"]["learn"]}개 가운데 실제로 한 번이라도 본 낱말 수입니다. 목표는 학습 낱말의 95%입니다. 「더 넣을 낱말」이 목표까지 남은 수이고 새 회화로 채웁니다. L4는 주제별로 골라 배우는 단계라 낱말 목표를 두지 않습니다. 오른쪽 칸은 레벨과 상관없이 L0 문장과 앱의 어느 회화에든 나오는 낱말 수입니다. 활용형은 자동 분석기로 원형을 잡아 셌습니다.</p></section>
<section><h2>새 회화 리뷰 진행</h2>
<p class="mut">{REVIEW_LEAD}</p>
<div class="tw" style="margin-top:12px"><table><thead><tr><th>레벨</th><th>쓴 편 수 / 목표</th><th>사용자 리뷰 끝</th><th>앱에 넣음</th><th style="text-align:left">리뷰 페이지</th></tr></thead><tbody>{rrows}</tbody></table></div>
<div class="tw" style="margin-top:12px"><table><thead><tr><th>묶음</th><th>레벨</th><th>편 수</th><th style="text-align:left">상태</th><th style="text-align:left">메모</th></tr></thead><tbody>{brows}</tbody></table></div></section>
<h1 style="margin-top:14px">절벽구간</h1>
<section><h2>구간 — L0 · L1 · L2 · L3 · L4</h2>
<p class="mut">2026년 12월 2일 확정. 「{e(M["label"])}」 안입니다.</p>
{bars}
<div class="tw" style="margin-top:14px"><table><thead><tr><th>구간</th><th>빈도 순위</th><th>낱말 수</th><th>덮는 몫</th><th>전체 누적</th><th>낱말 100개당 %p</th><th class="grp">지금 회화 65편에서 아는 낱말(누적)</th></tr></thead><tbody>{ctab}</tbody></table></div>
<h2 style="margin-top:22px">견주어 본 안</h2>
<div class="tw"><table id="cmp"><thead><tr><th>안</th><th>L0 끝</th><th>L1 끝</th><th>L2 끝</th><th>L3 끝</th><th>L4 끝</th></tr></thead><tbody>{cmp_}</tbody></table></div>
<p class="mut" style="margin-top:8px">「대사 전체 = 100%」는 뺀 이름·조각까지 분모에 넣은 것이고, 빈도표가 {nf(len(W))}위(누적 {D["tableCum"]}%)에서 끝나 뒤 구간이 정해지지 않습니다. 「60·70·80%」는 L0·L1을 뺀 나머지의 60·70·80%에서 L2·L3·L4를 끊는 12월 1일 방식입니다.</p>
<h2 style="margin-top:22px">구간별 특징</h2><div class="tw"><table><thead><tr><th>구간</th><th style="text-align:left">성격</th><th style="text-align:left">어떤 낱말인가</th><th style="text-align:left">보기</th></tr></thead><tbody>{frow}</tbody></table></div>
<p class="mut" style="margin-top:10px">학습 범위는 1~{nf(END)}위이고, 그 뒤는 학습범위 제외입니다.</p>
<p class="mut" style="margin-top:6px">끊는 법(it·es·pt·ru 와 같은 조건): L0는 전체의 60%. L1은 L0를 뺀 나머지의 55%. L2 · L3 · L4는 L0 · L1을 뺀 나머지의 60 · 70 · 80%. 감탄사 10개(oh · ah · hein · ben · eh · hé · euh · chut · aïe · hélas)는 모집단에서 뺐습니다. 빈도표가 2,502개까지라 감탄사를 빼면 모집단은 2,500이 아니라 {nf(N)}개입니다. 전체 = 이름과 사전 밖 말을 뺀 상위 {nf(N)}개의 등장 횟수 합.</p></section>
<section><h2>그래프 1 — L0 포함, 전체 낱말로</h2><div class="fig">{g1}{legend}</div></section>
<section><h2>그래프 2 — L0 제외, {E_["L0"] + 1}위부터 남은 낱말로</h2><div class="fig">{g2}{legend}</div></section>
<section><h2>그래프 3 — L0 · L1 제외, {E_["L1"] + 1}위부터 남은 낱말로</h2><div class="fig">{g3}{legend}</div>
<p class="mut" style="margin-top:8px">가로축은 빈도표가 있는 {nf(N)}위까지입니다(베트남어 페이지는 3,000위까지). 그 뒤의 등장 횟수는 원본이 남아 있지 않습니다.</p></section>
<section><h2>낱말 목록 — {nf(END)}위가 기준</h2>
<p class="mut">학습 범위 안에서 가르치지 않을 낱말 {nex}개는 지우지 않고 「○○로 제외」라고 적었고, {nf(END + 1)}위부터는 「학습범위 제외」으로 두었습니다. 사람·지명과 사전에 없는 조각은 빈도표를 만들 때 이미 뺐습니다. 음향 자막 때문에 부풀었을 수 있는 낱말은 musique만 제외로 표시했고, rire · cri · bruit는 실제 대사에도 많이 나와 남겼습니다. 44개 낱말(1,400위 뒤)은 등장 횟수를 되찾지 못해 앞 낱말의 횟수로 채웠습니다.</p>
<div style="margin-top:14px">{lists}</div></section>
</main></body></html>'''
open(sys.argv[2], 'w', encoding='utf-8').write(page)
print(len(page), cnt, {l: WS[l] for l in LV})
