import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/cliff.dart';
import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/achievements.dart';
import '../services/tts_service.dart';
import '../services/word_service.dart' as ws;
import '../widgets/word_art_thumb.dart';
import 'word_quiz_screen.dart';
import '../core/embed_env.dart';

/// 절벽 단어 — 레마 빈도 1~2,000위를 절벽구간(R1~R5)별 **20어 단원**으로, 단어는 **네모 타일**로 보여 준다(사용자 지시 2026-11-07, 일본어앱과 같은 구조).
/// 위 버튼 「절벽구간 단어만 / 회화 단어 포함」 — 포함이면 회화에 나오지만 2,000위 밖인 단어(assets/data/freq/conv_words_fr.json)가
/// 「회화」 구간으로 뒤에 붙는다. 단어장은 그대로 두고 화면에서만 합친다.
class WordFreqScreen extends StatefulWidget {
  const WordFreqScreen({super.key});

  @override
  State<WordFreqScreen> createState() => _WordFreqScreenState();
}

const int kUnit = 20;

class _Tile {
  final int rank;
  final String word, ko, region; // region: R1~R5 · C(회화 단어)
  final bool excluded; // 비속어 — 목록에만 흐리게, 퀴즈·발음 없음
  const _Tile(this.rank, this.word, this.ko, this.region, {this.excluded = false});
}

class _Region {
  final String label;
  final Color color;
  const _Region(this.label, this.color);
}

class _WordFreqScreenState extends State<WordFreqScreen> {
  List<_Tile> _words = [];
  List<_Tile> _conv = [];
  bool _loading = true;
  bool _withConv = false;
  String _filter = 'ALL';

  static Map<String, _Region> get _regions {
    final c = kWordCliffs;
    return {
      'ALL': _Region(tr('전체'), AppColors.sumi),
      'R1': _Region('${kCliffNames[0]} · 1-${c[0]}', AppColors.beni),
      'R2': _Region('${kCliffNames[1]} · ${c[0] + 1}-${c[1]}', AppColors.beniLight),
      'R3': _Region('${kCliffNames[2]} · ${c[1] + 1}-${c[2]}', AppColors.kinDeep),
      'R4': _Region('${kCliffNames[3]} · ${c[2] + 1}-${c[3]}', AppColors.matcha),
      'R5': _Region('${kCliffNames[4]} · ${c[3] + 1}-${c[4]}', AppColors.ai),
      'R6': _Region('${cliffLabel('R6')} · ${c[4] + 1}-$kWordCap', AppColors.muted),
      'C': _Region(tr('회화'), AppColors.ai),
    };
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await ws.WordService.instance.ensureLoaded();
    final entries = [
      for (final w in ws.WordService.instance.all)
        if (w.rank >= 1 && w.rank <= kWordCap) _Tile(w.rank, w.word, w.ko, regionOf(w.rank)),
      // 제외 낱말은 지우지 않고 까닭을 적어 보여 준다(베트남어 기준 2026-12-03). 뜻은 싣지 않는다.
      for (final w in ws.WordService.instance.excluded)
        if (w.rank >= 1 && w.rank <= kWordCap) _Tile(w.rank, w.word, '', regionOf(w.rank), excluded: true),
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    final conv = <_Tile>[];
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/freq/conv_words_fr.json'))) as Map<String, dynamic>;
      var n = 0;
      for (final w in (j['words'] as List).cast<Map<String, dynamic>>()) {
        if (ws.isExcludedWord(w['word'] as String)) continue;
        conv.add(_Tile(++n, w['word'] as String, (w['ko'] as String?) ?? '', 'C'));
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _words = entries;
      _conv = conv;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pool = _withConv ? [..._words, ..._conv] : _words;
    final filtered = _filter == 'ALL' ? pool : pool.where((w) => w.region == _filter).toList();
    final units = ws.chunkTeachable<_Tile>(filtered, (w) => w.excluded, kUnit); // 제외 낱말은 20어에 세지 않는다
    final regions = _regions;
    final chips = regions.entries.where((e) => e.key != 'C' || _withConv).toList();

    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        actions: [
          if (!_loading)
            IconButton(
              key: const ValueKey('word-quiz'),
              tooltip: tr('퀴즈 복습'),
              icon: const Icon(Icons.quiz_outlined),
              onPressed: () {
                final pool = _filter == 'ALL' ? _words : _words.where((w) => w.region == _filter).toList();
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => WordQuizScreen(onRight: (w) => Achieve.mark('cliff_word', w), words: [for (final w in pool) if (!w.excluded && w.ko.isNotEmpty) GQWord(w.word, '', UiLang.trWord(w.ko))])));
              },
            ),
        ],
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('자주 쓰는 단어'), style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(trf('회화 빈도 {0}위 · {1}어 단원 · 탭하면 발음', ['2,000', kUnit]), style: const TextStyle(color: AppColors.sumiLight, fontSize: 10)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.beni))
          : Column(
              children: [
                Container(
                  color: AppColors.washiDeep,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _ModeButton(
                            label: tr('절벽구간 단어만'),
                            selected: !_withConv,
                            onTap: () => setState(() {
                              _withConv = false;
                              if (_filter == 'C') _filter = 'ALL';
                            }),
                          ),
                          const SizedBox(width: 8),
                          _ModeButton(label: trf('회화 단어 포함 (+{0})', [_conv.length]), selected: _withConv, onTap: () => setState(() => _withConv = true)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 32,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: chips.map((e) {
                            final selected = _filter == e.key;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () => setState(() => _filter = e.key),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: selected ? e.value.color : AppColors.washi,
                                    border: Border.all(color: e.value.color, width: selected ? 1.5 : 0.8),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(e.value.label, style: TextStyle(color: selected ? AppColors.washi : e.value.color, fontWeight: FontWeight.w600, fontSize: 12)),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => ListView.builder(
                      padding: EdgeInsets.fromLTRB(12, 8, 12, 16 + bottomInset(context)),
                      itemCount: units.length,
                      itemBuilder: (context, i) => _UnitBlock(index: i + 1, words: units[i], regions: regions, width: c.maxWidth),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.sumi : AppColors.washi,
              border: Border.all(color: selected ? AppColors.sumi : AppColors.line),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(label, style: TextStyle(color: selected ? AppColors.washi : AppColors.sumi, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
        ),
      );
}

/// 한 단원 = 20어. 머리줄(단원 번호·순위 범위·구간) + 네모 타일 격자.
class _UnitBlock extends StatelessWidget {
  final int index;
  final List<_Tile> words;
  final Map<String, _Region> regions;
  final double width;
  const _UnitBlock({required this.index, required this.words, required this.regions, required this.width});

  @override
  Widget build(BuildContext context) {
    final first = words.first;
    final last = words.last;
    final region = regions[first.region];
    final range = first.region == 'C' ? trf('회화 {0}-{1}', [first.rank, last.rank]) : '#${first.rank}-${last.rank}';
    final cols = (width / 112).floor().clamp(3, 8); // 칸 너비 기준 — 넓은 화면의 오른쪽 칸에서도 맞게
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 6, 2, 6),
            child: Row(
              children: [
                Text(trf('{0}단원', [index]), style: const TextStyle(color: AppColors.sumi, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Text(range, style: const TextStyle(color: AppColors.sumiLight, fontSize: 11)),
                const Spacer(),
                if (region != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: region.color, borderRadius: BorderRadius.circular(4)),
                    child: Text(first.region == 'C' ? tr('회화') : cliffLabel(first.region), style: const TextStyle(color: AppColors.washi, fontSize: 10, fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 6, crossAxisSpacing: 6, childAspectRatio: 0.9),
            itemCount: words.length,
            itemBuilder: (context, i) => _WordTile(w: words[i], color: regions[words[i].region]?.color ?? AppColors.sumi),
          ),
        ],
      ),
    );
  }
}

/// 네모 타일 — 순위 · 그림(있으면) · 단어 · 뜻 한 줄. 탭하면 발음.
class _WordTile extends StatelessWidget {
  final _Tile w;
  final Color color;
  const _WordTile({required this.w, required this.color});

  @override
  Widget build(BuildContext context) => w.excluded ? _excludedTile() : _tile();

  /// 제외 낱말 — 흐리게, 누를 수 없고(발음·카드 없음) 뜻 대신 까닭만.
  Widget _excludedTile() => Container(
        key: ValueKey('word-excluded-${w.word}'),
        decoration: BoxDecoration(color: AppColors.washiDeep, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Align(alignment: Alignment.centerLeft, child: Text('#${w.rank}', style: const TextStyle(fontSize: 9, color: AppColors.muted, fontWeight: FontWeight.w600))),
            const Spacer(),
            FittedBox(fit: BoxFit.scaleDown, child: Text(w.word, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.muted))),
            const SizedBox(height: 2),
            FittedBox(fit: BoxFit.scaleDown, child: Text(tr('제외 — 비속어'), maxLines: 1, style: const TextStyle(fontSize: 10, color: AppColors.muted))),
            const Spacer(),
          ],
        ),
      );

  Widget _tile() => InkWell(
        onTap: () => TtsService.instance.speak(w.word),
        child: Container(
          decoration: BoxDecoration(color: AppColors.washi, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8), boxShadow: kCardShadow),
          padding: const EdgeInsets.all(6),
          child: LayoutBuilder(
            builder: (context, c) {
              // 글자 세 줄(순위·낱말·뜻)과 틈이 들어갈 자리(약 52)를 남기고 그림 크기를 잡는다 — 좁은 화면에서 칸이 넘치지 않게
              final art = (c.maxHeight * 0.42).clamp(20.0, (c.maxHeight - 52).clamp(20.0, 72.0));
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(w.region == 'C' ? tr('회화') : '#${w.rank}', style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 2),
                  WordArtThumb(word: w.word, rank: w.region == 'C' ? null : w.rank, size: art),
                  const SizedBox(height: 4),
                  FittedBox(fit: BoxFit.scaleDown, child: Text(w.word, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.sumi))),
                  if (w.ko.isNotEmpty)
                    Text(UiLang.trWord(w.ko), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.sumiLight)),
                ],
              );
            },
          ),
        ),
      );
}
