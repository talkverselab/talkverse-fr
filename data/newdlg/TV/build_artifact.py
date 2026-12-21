#!/usr/bin/env python3
"""프랑스어 필수 회화 10편을 한 장짜리 HTML 로(한 화면 한 편, 채팅형).
사용: python3 data/newdlg/TV/build_artifact.py <out.html>
tv_01~10 = data/newdlg/TV/tv_NN.json(초안. 앱·서버의 tv_01~05 는 assets 쪽 옛 판)."""
import json, sys, html
from pathlib import Path
ROOT = Path(__file__).resolve().parents[3]

def load():
    eps = []
    for i in range(1, 11):
        eid = f'tv_{i:02d}'
        j = json.load(open(ROOT / 'data/newdlg/TV' / (eid + '.json'), encoding='utf-8'))
        eps.append(dict(
            id=eid, new=i > 5, title=j['title'], emoji=j.get('emoji', ''), scene=j.get('scene', ''),
            where=j.get('where', ''), goal=j.get('goal', ''), reason=j['topic_reason'],
            speakers=j['speakers'],
            turns=[dict(s=t['speaker'], fr=t['fr'], rd=t.get('rd', ''), ko=t['ko'], note=t.get('note', '')) for t in j['turns']]))
    return eps

CSS = r'''
:root{
  /* 한 화면 한 편: 가로로 넘기는 카드, 안에서는 채팅 말풍선 */
  --bg:#f3f4f8; --card:#ffffff; --ink:#1b2033; --muted:#5d657d; --line:#dfe3ee;
  --accent:#3450b8; --accent-ink:#ffffff; --mine:#e3e9ff; --theirs:#f1f2f6; --flag:#c2410c;
  --display:"Fraunces","Noto Serif KR",Georgia,serif; --body:"Noto Sans KR","Helvetica Neue",Arial,sans-serif;
}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){
  --bg:#12141c; --card:#1b1e2a; --ink:#e9ebf4; --muted:#9aa2ba; --line:#2c3142;
  --accent:#8fa4ff; --accent-ink:#10131f; --mine:#27305a; --theirs:#252938; --flag:#fdba74; color-scheme:dark}}
:root[data-theme="dark"]{
  --bg:#12141c; --card:#1b1e2a; --ink:#e9ebf4; --muted:#9aa2ba; --line:#2c3142;
  --accent:#8fa4ff; --accent-ink:#10131f; --mine:#27305a; --theirs:#252938; --flag:#fdba74; color-scheme:dark}
*{box-sizing:border-box}
html,body{height:100%;margin:0}
body{background:var(--bg);color:var(--ink);font-family:var(--body);font-size:16px;line-height:1.55;display:flex;flex-direction:column}
header{padding:14px 16px 10px;display:flex;flex-wrap:wrap;gap:10px 16px;align-items:center;border-bottom:1px solid var(--line);background:var(--card)}
h1{font-family:var(--display);font-size:1.35rem;margin:0;font-weight:600;letter-spacing:-.01em}
.sub{color:var(--muted);font-size:.85rem;flex:1 1 220px}
nav{display:flex;gap:6px;flex-wrap:wrap}
nav a{min-width:34px;height:34px;padding:0 8px;border-radius:17px;border:1px solid var(--line);color:var(--ink);text-decoration:none;display:flex;align-items:center;justify-content:center;font-size:.85rem;font-variant-numeric:tabular-nums}
nav a.on{background:var(--accent);color:var(--accent-ink);border-color:var(--accent)}
nav a:focus-visible,button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
#deck{flex:1;min-height:0;display:flex;overflow-x:auto;scroll-snap-type:x mandatory}
section{flex:0 0 100%;min-width:0;scroll-snap-align:start;overflow-y:auto;padding:18px 16px 40px}
.wrap{max-width:680px;margin:0 auto;display:flex;flex-direction:column;gap:14px}
.head{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:16px 18px;display:flex;flex-direction:column;gap:8px}
.num{font-size:.8rem;color:var(--muted);display:flex;gap:8px;align-items:center;font-variant-numeric:tabular-nums}
.tag{font-size:.72rem;padding:1px 8px;border-radius:10px;border:1px solid var(--flag);color:var(--flag)}
h2{font-family:var(--display);font-size:1.3rem;margin:0;font-weight:600;text-wrap:balance}
dl{margin:0;display:grid;grid-template-columns:auto 1fr;gap:4px 12px;font-size:.9rem}
dt{color:var(--muted);white-space:nowrap}
dd{margin:0}
.chat{display:flex;flex-direction:column;gap:10px}
.t{max-width:86%;display:flex;flex-direction:column;gap:2px}
.t.a{align-self:flex-end;align-items:flex-end}
.who{font-size:.75rem;color:var(--muted);padding:0 6px}
.b{background:var(--theirs);border-radius:16px;padding:9px 13px;display:flex;flex-direction:column;gap:2px}
.t.a .b{background:var(--mine)}
.fr{font-size:1.05rem;font-weight:500}
.rd{font-size:.78rem;color:var(--muted)}
.ko{font-size:.92rem}
.note{font-size:.78rem;color:var(--muted);padding:0 6px;max-width:100%}
.pager{display:flex;justify-content:space-between;gap:10px;margin-top:8px}
button{font:inherit;padding:8px 16px;border-radius:18px;border:1px solid var(--line);background:var(--card);color:var(--ink);cursor:pointer}
button[disabled]{opacity:.35;cursor:default}
@media (prefers-reduced-motion:no-preference){#deck{scroll-behavior:smooth}}
'''

JS = r'''
const deck=document.getElementById('deck'),secs=[...deck.children],links=[...document.querySelectorAll('nav a')];
function cur(){return Math.round(deck.scrollLeft/deck.clientWidth)}
function go(i){i=Math.max(0,Math.min(secs.length-1,i));deck.scrollTo({left:i*deck.clientWidth})}
function mark(){const i=cur();links.forEach((a,k)=>a.classList.toggle('on',k===i))}
deck.addEventListener('scroll',mark,{passive:true});
links.forEach((a,k)=>a.addEventListener('click',e=>{e.preventDefault();go(k);try{history.replaceState(null,'',a.hash)}catch(_){}}));
document.addEventListener('click',e=>{const b=e.target.closest('button[data-d]');if(b)go(cur()+ +b.dataset.d)});
addEventListener('keydown',e=>{if(e.key==='ArrowRight')go(cur()+1);if(e.key==='ArrowLeft')go(cur()-1)});
function fromHash(){const k=secs.findIndex(s=>'#'+s.id===location.hash);if(k>=0){const sb=deck.style.scrollBehavior;deck.style.scrollBehavior='auto';go(k);deck.style.scrollBehavior=sb}mark()}
addEventListener('hashchange',fromHash);fromHash();
'''

def render(eps):
    e = html.escape
    nav = ''.join(f'<a href="#{x["id"].replace("_", "-")}" title="{e(x["title"])}">{i + 1}</a>' for i, x in enumerate(eps))
    out = []
    for i, x in enumerate(eps):
        names = {k: ('나(학습자)' if v == '{name}' else v) for k, v in x['speakers'].items()}
        rows = []
        for t in x['turns']:
            a = ' a' if t['s'] == 'A' else ''
            fix = lambda s: e(s.replace('{name}', '○○'))
            rows.append(f'<div class="t{a}"><span class="who">{e(names[t["s"]])}</span><div class="b"><span class="fr" lang="fr">{fix(t["fr"])}</span>'
                        f'<span class="rd">{fix(t["rd"])}</span><span class="ko">{fix(t["ko"])}</span></div>'
                        + (f'<span class="note">{e(t["note"])}</span>' if t['note'] else '') + '</div>')
        tag = '<span class="tag">새 편 · 초안</span>' if x['new'] else '<span class="tag">다시 쓴 편 · 초안</span>'
        out.append(f'''<section id="{x['id'].replace('_', '-')}"><div class="wrap">
<div class="head"><div class="num">{i + 1} / {len(eps)} · {x['id']} {tag}</div><h2>{e(x['emoji'])} {e(x['title'])}</h2>
<dl><dt>주제</dt><dd>{e(x['goal'])}</dd><dt>고른 까닭</dt><dd>{e(x['reason'])}</dd><dt>장면</dt><dd>{e(x['scene'])}</dd></dl></div>
<div class="chat">{''.join(rows)}</div>
<div class="pager"><button data-d="-1"{' disabled' if i == 0 else ''}>이전 편</button><button data-d="1"{' disabled' if i == len(eps) - 1 else ''}>다음 편</button></div>
</div></section>''')
    return f'''<!DOCTYPE html>
<html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>프랑스어 필수 회화</title>
<meta name="claude:search" content="프랑스어 학습 앱의 필수 회화 10편 원고 모음. 한 화면에 한 편씩 채팅 말풍선으로 화자, 프랑스어 원문, 한글 독음, 한국어 뜻을 보여 주고 편 머리에 주제와 고른 까닭을 적었다. 번호 단추나 좌우 화살표로 편을 넘긴다. 숫자, 시간, 요일, 돈, 큰 숫자, 명사의 성, tu와 vous, avoir, 과거 시제.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,500;9..144,600&family=Noto+Sans+KR:wght@400;500&display=swap">
<style>{CSS}</style></head><body>
<header><h1>프랑스어 필수 회화</h1><span class="sub">10편 · 1~5 는 다시 쓴 편, 6~10 은 새 편 · 모두 초안 · 좌우로 넘기기</span><nav aria-label="편 고르기">{nav}</nav></header>
<main id="deck">{''.join(out)}</main>
<script>{JS}</script></body></html>'''

if __name__ == '__main__':
    Path(sys.argv[1]).write_text(render(load()), encoding='utf-8')
    print('ok', sys.argv[1])
