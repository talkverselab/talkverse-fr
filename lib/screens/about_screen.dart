import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/cliff.dart';
import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/word_service.dart';

/// 앱 소개 — 이 앱의 뼈대인 **절벽구간**을 설명한다(사용자 지시 2026-11-07, 일본어앱과 같은 구조. 프랑스어는 문자 기준 절벽이 없어 단어 기준만).
/// 공개 저장소 규칙: 말뭉치 제공처·작품 이름은 적지 않는다. 숫자 출처 docs/CLIFF_FR.md.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        appBar: AppBar(
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr('앱 소개'), style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(tr('절벽구간 — 이 앱이 단어를 나누는 기준'), style: const TextStyle(color: AppColors.sumiLight, fontSize: 10)),
            ],
          ),
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
          children: [
            _Lead(text: tr('프랑스어권 영화·드라마 대사에서 자주 나오는 말은 아주 적습니다. 많이 쓰는 원형 2,500개를 100%로 놓으면 처음 39개 단어가 60%, 198개면 82%를 덮습니다. 그 뒤로는 단어를 더 외워도 들리는 비율이 조금씩만 오릅니다 — 이 급한 경사를 「절벽」이라 부르고, 절벽을 따라 구간(L0~L4)을 나눕니다.')),
            const SizedBox(height: 18),
            _H(tr('1. 단어 기준')),
            _CliffTable(note: tr('활용형을 원형으로 모은 기본형 1개 = 단어 1개(관사·전치사도 각각). 학습 범위는 L4 끝 1,238위까지이고, 2,000위까지는 「학습범위 밖」으로 목록에만 보입니다.')),
            const SizedBox(height: 18),
            _H(tr('2. 산출 방식')),
            _Para(tr('말뭉치 — 프랑스어권에서 제작한 영화·드라마의 대사 자막 25,390개(1억 2,588만 토큰). 사람·지명, 자막 기호·조각은 뺐습니다.')),
            _Para(tr('빈도 — 각 단어의 등장 횟수 ÷ 전체 등장 횟수. 가중치 없음.')),
            _Para(tr('구간 — 많이 쓰는 원형 2,500개의 빈도 합을 100%로 놓고, 누적 60% 직전까지가 L0, L0 를 뺀 나머지의 55% 직전까지가 L1, L0·L1 을 뺀 나머지의 60%·70%·80% 직전까지가 L2·L3·L4 입니다.')),
            const SizedBox(height: 18),
            _H(tr('3. 앱에서 쓰는 곳')),
            _Para(tr('절벽 단어 — L0→L4 순서로 20어씩 한 단원. 「회화 단어 포함」을 누르면 이 앱의 회화에 나오는 단어가 「회화」 구간으로 뒤에 붙습니다.')),
            _Para(tr('회화 — 문장의 단어를 누르면 단어창에 그 단어의 구간과 순위가 나옵니다.')),
            const SizedBox(height: 24),
            Center(child: Text(tr('절벽 v2 · 단어 2026-11-03'), style: const TextStyle(color: AppColors.sumiLight, fontSize: 11))),
          ],
        ),
      );
}

class _Lead extends StatelessWidget {
  final String text;
  const _Lead({required this.text});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.washiDeep, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: const TextStyle(color: AppColors.sumi, fontSize: 14, height: 1.6)),
      );
}

class _H extends StatelessWidget {
  final String text;
  const _H(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w600)),
      );
}

class _Para extends StatelessWidget {
  final String text;
  const _Para(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.sumiLight, fontSize: 13, height: 1.55)),
      );
}

/// 구간표 — L0~L4 + 학습범위 밖: 순위 범위 · 개수 · 누적 %(원형 상위 2,500개 = 100%). 막대는 구간 등폭.
class _CliffTable extends StatelessWidget {
  final String note;
  const _CliffTable({required this.note});

  static const _colors = [AppColors.beni, AppColors.kinDeep, AppColors.matcha, AppColors.ai, AppColors.rojoLight, AppColors.muted];

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(future: WordService.instance.ensureLoaded(), builder: (context, _) => _table());

  /// 개수는 앱에 실제로 나오는 낱말 수(비속어 제외) — 단어장을 읽기 전에는 순위 폭.
  static int _count(int from, int to) {
    final w = WordService.instance;
    return w.count == 0 ? to - from + 1 : w.countBetween(from, to);
  }

  Widget _table() {
    final unit = tr('어');
    final rows = <(String, String, String, String)>[];
    var prev = 0;
    for (var i = 0; i < kWordCliffs.length; i++) {
      final end = kWordCliffs[i];
      rows.add((kCliffNames[i], '${prev + 1}-$end', '${_count(prev + 1, end)}$unit', '${kWordCliffPct[i]}%'));
      prev = end;
    }
    rows.add((cliffLabel('R6'), '${prev + 1}-$kWordCap', '${_count(prev + 1, kWordCap)}$unit', '$kWordCapPct%'));
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Expanded(
                    child: Container(
                      height: 10,
                      margin: EdgeInsets.only(right: i < 4 ? 2 : 0),
                      decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.line, width: i == 0 ? 0 : 0.6))),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2)),
                    child: Text(rows[i].$1, style: const TextStyle(color: AppColors.washi, fontSize: 10, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(rows[i].$2, style: const TextStyle(color: AppColors.sumi, fontSize: 13, fontWeight: FontWeight.w600))),
                  SizedBox(width: 64, child: Text(rows[i].$3, textAlign: TextAlign.right, style: const TextStyle(color: AppColors.sumiLight, fontSize: 12))),
                  SizedBox(
                    width: 84,
                    child: Text(trf('누적 {0}', [rows[i].$4]), textAlign: TextAlign.right, style: const TextStyle(color: AppColors.sumi, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Text(note, style: const TextStyle(color: AppColors.sumiLight, fontSize: 11, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
