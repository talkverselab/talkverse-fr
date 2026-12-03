#!/usr/bin/env python3
"""생성된 문장 조각을 받아쓰기로 검사하고, 나쁜 조각의 재생성 작업을 만든다(mlx-whisper 필요).
  python qa.py <wav폴더> <편id>... [--jobs <moss_jobs.json>]   결과는 <wav폴더>/qa.json 에 쌓인다(조각 → sim·dur·tries·ok)
소문자로 바꿔 글자·숫자만 남겨 견준다(띄어쓰기·문장부호 무시). 나쁨 = 비슷함 0.90 미만·앞뒤 낱말 누락 또는 길이가 글자 수에 견줘 지나치게 길거나 짧음.
재생성본은 PC 의 out/fr/retake/<편>/<조각>.t<N>.wav — 받아 온 뒤 다시 돌리면 가장 잘 나온 판을 본 파일로 고른다. 세 번 해도 나쁘면 가장 나은 판을 쓰고 qa.json 에 ok=false 로 남긴다."""
import collections, difflib, glob, json, os, re, shutil, subprocess, sys, unicodedata
import mlx_whisper
import ttslib as L
M = 'mlx-community/whisper-large-v3-turbo'
SAY = [(r'\b19 ?h ?30\b', 'dix-neuf heures trente'), (r'\b20 ?h\b', 'vingt heures'), (r'\b12\b', 'douze'), (r'\b22\b', 'vingt-deux')]
TRIES = int(os.environ.get('TTS_TRIES', 3))   # 재생성 횟수(L0 는 2)
PASS = 0.90   # DIALOGUE_AUDIO §5. 잡음·속도 수치는 들어 볼 조각을 고르는 체라 재생성 근거로 쓰지 않는다
norm = lambda s: re.sub(r'[^a-z0-9]', '', unicodedata.normalize('NFD', s.lower().replace('œ', 'oe').replace('æ', 'ae')).encode('ascii', 'ignore').decode())   # 프랑스어: 소문자·악상 제거 뒤 공백·문장부호 제거


def words(s):
    return re.findall(r'[a-z0-9]+', unicodedata.normalize('NFD', s.lower().replace('œ', 'oe').replace('æ', 'ae')).encode('ascii', 'ignore').decode())


def dur(f):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout or 0)


def peak(f):
    o = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', 'volumedetect', '-f', 'null', '-'], capture_output=True, text=True).stderr
    m = re.search(r'max_volume: (-?[\d.]+) dB', o)
    return float(m.group(1)) if m else -99.0


def score(f, text):
    w = norm(text); d = dur(f)
    if d <= 0 or peak(f) < -30:            # 거의 무음으로 나온 조각(생성 실패)
        return 0.0, d, False
    if d > 2.2 + 0.17 * len(w):           # 라틴 글자 하나 ≈ 0.07초. 지나치게 길면 군말이 붙은 것으로 본다
        return 0.0, d, True
    if d < 0.025 * len(w):
        return 0.0, d, False
    if len(w) <= 4:                       # 아주 짧은 말은 받아쓰기를 믿을 수 없다 — 길이만 본다
        return (1.0 if d <= 2.0 else 0.0), d, d > 2.0
    raw = mlx_whisper.transcribe(f, path_or_hf_repo=M, language='fr', condition_on_previous_text=False)['text']
    for x, y in SAY:   # 받아쓰기가 숫자로 적은 것을 글자로 맞춘다
        raw = re.sub(x, y, raw)
    a, b = words(text), words(raw)
    extra = len(b) > len(a) and bool(collections.Counter(b) - collections.Counter(a))   # 군말: 대본에 없는 낱말이 더 붙음(「Euh…」 등)
    if not b or a[0] != b[0] or a[-1] != b[-1]:   # 앞뒤 낱말이 빠지면 유사도가 높아도 불합격
        return 0.0, d, extra
    return difflib.SequenceMatcher(None, w, norm(raw)).ratio(), d, extra


def main():
    a = sys.argv[1:]; jobs_out = None
    if '--jobs' in a:
        i = a.index('--jobs'); jobs_out = a[i + 1]; a = a[:i] + a[i + 2:]
    wav, eps = a[0], a[1:]
    qf = f'{wav}/qa.json'; Q = json.load(open(qf, encoding='utf-8')) if os.path.exists(qf) else {}
    jobs = []; bad = 0
    for ep in eps:
        for name, voice, emo, text in L.seg_files(ep):
            k = f'{ep}/{name}'; f = f'{wav}/{k}'; q = Q.setdefault(k, {'tries': 0})
            if not os.path.exists(f):
                c = sorted(glob.glob(f'{wav}/retake/{k[:-4]}.t*.wav'))
                if c:
                    os.makedirs(os.path.dirname(f), exist_ok=True)
                    shutil.copy(c[0], f)
                else:                     # 계획이 바뀌어 없어진 조각 — PC 의 옛 파일을 건너뛰지 않도록 retake 경로로 만든다
                    q.update(sim=0.0, ok=False); bad += 1
                    if q['tries'] < TRIES:
                        q['tries'] += 1
                        jobs.append({**L.job(ep, name, voice, emo, text, out=f"fr/retake/{k[:-4]}.t{q['tries']}.wav"), 'seed': 42 + 97 * q['tries']})
                    continue
            st = os.stat(f); key = f'{st.st_size}:{int(st.st_mtime)}:{text}'
            if 'sim' not in q or q.get('key') != key:   # 이름만으로 점수를 기억하면 같은 이름으로 다시 만든 조각에 옛 합격이 남는다(ko c6433c4, 2026-11-23)
                q['sim'], q['dur'], q['extra'] = score(f, text); q['key'] = key
            for c in sorted(glob.glob(f'{wav}/retake/{k[:-4]}.t*.wav')):          # 받아 온 재생성본 중 더 나은 것을 본 파일로
                s, d, x = score(c, text)
                if s > q['sim']:
                    shutil.copy(c, f); q['sim'], q['dur'], q['extra'] = s, d, x
                    st = os.stat(f); q['key'] = f'{st.st_size}:{int(st.st_mtime)}:{text}'
                os.remove(c)
            q['ok'] = q['sim'] >= PASS
            if not q['ok']:
                bad += 1
                if q['tries'] < TRIES:
                    q['tries'] += 1
                    jobs.append({**L.job(ep, name, voice, emo, text, out=f"fr/retake/{k[:-4]}.t{q['tries']}.wav"), 'seed': 42 + 97 * q['tries']})
    json.dump(Q, open(qf, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    if jobs_out:
        json.dump(jobs, open(jobs_out, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(f'QA 편 {len(eps)} 나쁨 {bad} 재생성 {len(jobs)}')


if __name__ == '__main__':
    main()
