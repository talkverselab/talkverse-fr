#!/usr/bin/env python3
"""content_src → 번역 묶음 data/i18n/content_chunks/NN.json(300문장씩, 배우는 차례). 번역을 시작한 뒤에는 다시 돌리지 말 것(번호가 바뀐다)."""
import json
from pathlib import Path
R = Path(__file__).resolve().parents[2] / 'data/i18n'
rows = []
for a in ('sentences', 'grammar', 'vocab', 'freq', 'curriculum_fr', 'dialogues'):
    rows += json.loads((R / f'content_src/{a}.json').read_text(encoding='utf-8'))
(R / 'content_chunks').mkdir(exist_ok=True)
for i in range(0, len(rows), 300):
    (R / f'content_chunks/{i // 300 + 1:02d}.json').write_text(json.dumps(rows[i:i + 300], ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
print(len(rows), '문장', (len(rows) + 299) // 300, '묶음')
