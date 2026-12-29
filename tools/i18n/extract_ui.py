#!/usr/bin/env python3
"""화면 문구 뽑기 — lib/**/*.dart 의 한국어 문자열을 번역 원본 `data/i18n/ui_src.json` 으로.

  python3 tools/i18n/extract_ui.py

· 보간(`$이름`, `${식}`)이 든 문자열은 자리표 `{0}`,`{1}`… 로 바꿔 틀(t)로, 나머지는 문장(s)으로 낸다.
· 붙여 쓴 문자열('가' '나')은 이어서 한 문장으로 본다. 주석은 뺀다.
· 번역 묶음 = assets/data/i18n/<코드>.json {"s": {한국어: 번역}, "t": [[한국어 틀, 번역 틀]]} — tools/i18n/pack_ui.py 가 만든다.
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')


# 이미 나간 빌드가 쓰는 문구 — 지금 코드에는 없어도 서버 번역 묶음에서 빼면 그 빌드에 한국어로 나온다(빌드 61까지, 12-25)
KEEP = (
    '그림을 내려받는 중', '그림 내려받기', '처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.', '그림 {0}장 · 약 {1}MB',
    '나중에 — 그림은 볼 때마다 받기', '그림 {0}장을 받지 못했습니다. 다음에 앱을 켤 때 다시 받습니다.', '나중에 — 앱 먼저 열기(뒤에서 계속 받음)',
    '제외 — 비속어',
)


def literals(src):
    """(문자열 조각 목록)들을 낸다 — 붙여 쓴 것끼리 한 묶음."""
    i, n, group, out = 0, len(src), [], []
    while i < n:
        c = src[i]
        if src.startswith('//', i):
            i = src.find('\n', i)
            i = n if i < 0 else i
            continue
        if src.startswith('/*', i):
            j = src.find('*/', i)
            i = n if j < 0 else j + 2
            continue
        raw = c == 'r' and i + 1 < n and src[i + 1] in '\'"' and (i == 0 or not (src[i - 1].isalnum() or src[i - 1] == '_'))
        if c in '\'"' or raw:
            if raw:
                i += 1
            q = src[i]
            tri = src.startswith(q * 3, i)
            end = q * 3 if tri else q
            i += len(end)
            parts, buf = [], ''
            while i < n and not src.startswith(end, i):
                ch = src[i]
                if ch == '\\' and not raw:
                    nx = src[i + 1]
                    buf += {'n': '\n', 't': '\t'}.get(nx, nx)
                    i += 2
                elif ch == '$' and not raw:
                    if src[i + 1] == '{':
                        d, j = 1, i + 2
                        while d:
                            if src[j] == '{': d += 1
                            elif src[j] == '}': d -= 1
                            elif src[j] in '\'"':      # 식 안의 문자열은 건너뛴다
                                qq = src[j]; j += 1
                                while src[j] != qq:
                                    j += 2 if src[j] == '\\' else 1
                            j += 1
                        parts.append(buf); buf = ''; parts.append(None); i = j
                    else:
                        m = re.match(r'\$[A-Za-z_][A-Za-z0-9_]*', src[i:])
                        if m:
                            parts.append(buf); buf = ''; parts.append(None); i += m.end()
                        else:
                            buf += ch; i += 1
                else:
                    buf += ch; i += 1
            parts.append(buf)
            i += len(end)
            group.append(parts)
            continue
        if not c.isspace():
            if group: out.append(group); group = []
        i += 1
    if group: out.append(group)
    return out


def main():
    S, T = {}, {}
    for p in sorted(glob.glob(str(ROOT / 'lib/**/*.dart'), recursive=True)):
        if Path(p).name in ('l10n_dict.dart', 'l10n_account.dart'): continue   # 옛 사전(키는 화면 코드에 그대로 있다)

        for g in literals(Path(p).read_text(encoding='utf-8')):
            flat = [x for parts in g for x in parts]
            text = ''.join('\0' if x is None else x for x in flat)
            if not HAN.search(text): continue
            if '\0' not in text:
                S.setdefault(text, Path(p).name)
            else:
                k = 0
                def rep(_):
                    nonlocal k; k += 1; return '{%d}' % (k - 1)
                tpl = re.sub('\0', rep, text)
                if HAN.search(re.sub(r'\{\d+\}', '', tpl)): T.setdefault(tpl, Path(p).name)
    # 보간 식 안의 tr('…')·trf('…')·ta('…')·taf('…') 는 위에서 건너뛰므로 따로 줍는다
    for p in sorted(glob.glob(str(ROOT / 'lib/**/*.dart'), recursive=True)):
        if Path(p).name in ('l10n_dict.dart', 'l10n_account.dart'): continue
        for m in re.finditer(r"\b(?:trf?|taf?)\(\s*'((?:[^'\\$]|\\.)*)'", Path(p).read_text(encoding='utf-8')):
            text = re.sub(r"\\(.)", lambda x: {'n': '\n', 't': '\t'}.get(x[1], x[1]), m[1])
            if HAN.search(text): S.setdefault(text, Path(p).name)
    # 코드 밖 화면 문구: L0 동네 지도 장소 이름·상황 묶음 제목(12-13, hi a00368d 본보기) — 화면에서 tr() 로 옮긴다
    for f, field in (('assets/data/map_places.json', 'name'), ('assets/data/sentences/fr_l0_bundles.json', 'title')):
        fp = ROOT / f
        if not fp.exists():
            continue
        d = json.loads(fp.read_text(encoding='utf-8'))
        items = d if isinstance(d, list) else next((v for v in d.values() if isinstance(v, list)), [])
        for it in items:
            t = it.get(field) if isinstance(it, dict) else None
            if isinstance(t, str) and HAN.search(t):
                S.setdefault(t, fp.name) if isinstance(S, dict) else S.add(t)
    # 토크버스 필수 회화(12-14) 편 제목 — 회화 목록 맨 위 줄이 tr() 로 옮긴다(서버 원고 series 가 있는 편)
    for fp in sorted((ROOT / 'assets/data/dialogues').glob('R*/*/*.json')):
        d = json.loads(fp.read_text(encoding='utf-8'))
        if d.get('series') and HAN.search(d.get('title', '')):
            S.setdefault(d['title'], fp.name) if isinstance(S, dict) else S.add(d['title'])
    for t in KEEP:
        S.setdefault(t, '옛 빌드')
    out = ROOT / 'data/i18n/ui_src.json'
    # 전에 뽑은 문구는 코드에서 없어져도 남긴다 — 빼면 이미 깔린 앱에서 한국어로 나온다(uk 공지 12-27)
    now = len(S), len(T)
    if out.exists():
        old = json.loads(out.read_text(encoding='utf-8'))
        for t in old['s']: S.setdefault(t, '옛 문구')
        for t in old['t']: T.setdefault(t, '옛 문구') if isinstance(T, dict) else T.add(t)
    print('코드에서 없어졌지만 남긴 옛 문구: 문장', len(S) - now[0], '틀', len(T) - now[1])
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps({'s': sorted(S), 't': sorted(T)}, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print('문장', len(S), '틀', len(T), '글자', sum(map(len, S)) + sum(map(len, T)), '→', out.relative_to(ROOT))


if __name__ == '__main__':
    main()
