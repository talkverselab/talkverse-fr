import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../services/achievements.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/ko_reading.dart';
import '../services/dialogue_audio.dart';
import '../services/script_sync.dart';
import '../services/usage.dart';
import '../widgets/l0_map.dart';

/// L0 「자주 쓰는 문장」 — 하루 20문장, 2일차부터 맨 위에 누적 복습(베트남어앱 l0_course_screen 과 같은 과정, 2026-12-02 사용자 「L0는 리뷰없이 바로 게시」).
/// 누적 복습 = 한국어 뜻을 보고 말해 본 뒤 카드를 뒤집고 **아는 문장만 체크**. 달성률 = 복습한 문장 가운데 아는 문장의 비율. 꾸짖는 말은 없다.
/// 자료 `assets/data/sentences/fr_l0_sentences.json`(원고 data/review/l0/fr_l0_draft.txt). 무료. 음성은 서버 목록(편 id `l0_…`)에 녹음이 있으면 녹음, 없으면 기기 TTS.
class L0Item {
  final String id, fr, rd, ko;
  const L0Item(this.id, this.fr, this.rd, this.ko);
}

/// 상황 묶음 하나(uk 12-13 L0 상황 지도) — `assets/data/sentences/fr_l0_bundles.json`. place = map_places.json 의 장소 id.
class L0Bundle {
  final String id, title, place;
  final List<String> ids;
  const L0Bundle(this.id, this.title, this.place, this.ids);
}

class L0Data {
  static const perDay = 20; // 묶음 표를 못 읽을 때만(옛 「하루 20문장」)
  static const asset = 'assets/data/sentences/fr_l0_sentences.json';
  static const bundleAsset = 'sentences/fr_l0_bundles.json';
  static Future<List<L0Item>>? _f;

  /// 상황 묶음(배우는 차례). 비면 옛 20문장 나눔.
  static List<L0Bundle> bundles = const [];

  /// 서버 원고가 새것이면 그것을(새 빌드 없이 문장 고침), 없으면 앱 안 것 — [ScriptSync].
  static Future<List<L0Item>> load() => _f ??= () async {
        try {
          bundles = parseBundles(await ScriptSync.instance.load(bundleAsset));
        } catch (_) {
          bundles = const [];
        }
        return parse(await ScriptSync.instance.load(asset.substring('assets/data/'.length)));
      }();

  static List<L0Bundle> parseBundles(String raw) => [
        for (final b in ((jsonDecode(raw) as Map<String, dynamic>)['sets'] as List).cast<Map<String, dynamic>>())
          L0Bundle(b['id'] as String, b['title'] as String, b['place'] as String, (b['ids'] as List).cast<String>()),
      ];

  /// 서버 원고가 새로 들어오면 읽어 둔 것을 버린다.
  static void clear() => _f = null;

  /// 묶음 [day](1부터)의 이름 — 묶음 표가 없으면 「N일차」.
  static String title(int day) => bundles.isEmpty || day > bundles.length ? trf('{0}일차', [day]) : tr(bundles[day - 1].title);

  static List<L0Item> parse(String raw) => [
        for (final x in (jsonDecode(raw) as Map<String, dynamic>)['sentences'] as List)
          L0Item(x['id'] as String, x['fr'] as String, x['rd'] as String? ?? '', x['ko'] as String? ?? ''),
      ];

  static int dayCount(List<L0Item> all) => bundles.isNotEmpty ? bundles.length : (all.length / perDay).ceil();
  static List<L0Item> _pick(List<L0Item> all, Iterable<String> ids) {
    final by = {for (final x in all) x.id: x};
    return [for (final id in ids) if (by[id] != null) by[id]!];
  }

  static List<L0Item> newOf(List<L0Item> all, int day) =>
      bundles.isNotEmpty ? _pick(all, bundles[day - 1].ids) : all.skip((day - 1) * perDay).take(perDay).toList();
  static List<L0Item> reviewOf(List<L0Item> all, int day) =>
      bundles.isNotEmpty ? _pick(all, [for (final b in bundles.take(day - 1)) ...b.ids]) : all.take((day - 1) * perDay).toList();
  static int rate(Set<String> known, List<L0Item> items) =>
      items.isEmpty ? 0 : (items.where((x) => known.contains(x.id)).length * 100 / items.length).round();

  /// 누적 복습 안내(사용자 원문 2026-11-25, 베트남어앱과 같음).
  static String message(int day) {
    if (day >= 10) return tr('놀랍지 않나요? 하루 10~20분이면 2주 만에 200문장을 80% 이상 말할 수 있어요.');
    if (day >= 6) return tr('한 주 더 복습하면 80%가 돼요.');
    if (day >= 5) return tr('5일을 채웠어요. 달성률이 50% 이상 올라갈 거예요.');
    return tr('달성률이 10%가 나와도 괜찮아요. 믿고 5일만 누적 복습해 보세요.');
  }
}

/// 칭찬 — 얼마 만에 오든, 몇 %든 칭찬한다.
class L0Cheer {
  static int step(int pct) => pct ~/ 10 * 10;
  static String? rate(int best, int pct) {
    final s = step(pct);
    if (s <= best || s == 0) return null;
    if (s >= 100) return tr('🏆 달성률 100%! 전부 말했어요. 정말 대단해요!');
    if (s >= 80) return trf('🎉 달성률 {0}% 달성! 목표였던 80%를 넘었어요!', [s]);
    if (s >= 50) return trf('🎉 달성률 {0}% 달성! 절반을 넘었어요. 입에 붙기 시작했어요.', [s]);
    return trf('👏 달성률 {0}% 달성! 이대로만 하면 돼요.', [s]);
  }

  static String gap(int? gap, int streak) {
    if (gap == null) return tr('🌱 첫 복습을 해냈어요. 시작이 제일 어려운 거예요!');
    if (gap <= 0) return tr('💪 오늘 또 했어요! 한 번 더 한 만큼 입에 더 붙어요.');
    if (gap == 1) return trf('🔥 {0}일째 매일 하고 있어요. 최고예요!', [streak]);
    if (gap <= 7) return tr('😊 다시 돌아왔어요. 다시 온 게 제일 잘한 거예요!');
    return tr('🤗 다시 돌아왔어요! 돌아온 것만으로 충분히 잘했어요.');
  }

  /// 복습 한 번을 기록하고 칭찬 줄들을 돌려준다.
  static Future<List<String>> record(int pct, {DateTime? now}) async {
    final p = await Prefs.getInstance();
    final t = now ?? DateTime.now();
    final today = DateTime(t.year, t.month, t.day);
    final last = DateTime.tryParse(p.getString('l0_last_v1') ?? '');
    final g = last == null ? null : today.difference(DateTime(last.year, last.month, last.day)).inDays;
    var streak = p.getInt('l0_streak_v1') ?? 0;
    streak = g == null ? 1 : g == 0 ? (streak < 1 ? 1 : streak) : g == 1 ? streak + 1 : 1;
    final best = p.getInt('l0_best_v1') ?? 0;
    final r = rate(best, pct);
    await p.setString('l0_last_v1', today.toIso8601String().substring(0, 10));
    await p.setInt('l0_streak_v1', streak);
    if (step(pct) > best) await p.setInt('l0_best_v1', step(pct));
    return [?r, gap(g, streak)];
  }
}

/// 기록 — 아는 문장(문장 id), 새 문장을 본 날.
class L0Progress {
  static Future<Set<String>> _get(String k) async => ((await Prefs.getInstance()).getStringList(k) ?? const []).toSet();
  static Future<Set<String>> known() => _get('l0_known_v1');
  /// 본 묶음(차례 번호). 옛 기록(`l0_days_v1` = 20문장 하루)은 처음 한 번 묶음 기록으로 옮긴다 — 그날 문장이 모두 든 묶음을 본 것으로.
  static Future<Set<String>> days() async {
    final p = await Prefs.getInstance();
    final cur = p.getStringList('l0_bundles_v1');
    if (cur != null) return cur.toSet();
    final old = (p.getStringList('l0_days_v1') ?? const []).map(int.tryParse).whereType<int>().toSet();
    final out = <String>{};
    if (old.isNotEmpty && L0Data.bundles.isNotEmpty) {
      final seen = <int>{for (final d in old) for (var i = (d - 1) * L0Data.perDay + 1; i <= d * L0Data.perDay; i++) i};
      for (var i = 0; i < L0Data.bundles.length; i++) {
        final nums = L0Data.bundles[i].ids.map((x) => int.tryParse(x.substring(1)) ?? -1);
        if (nums.every(seen.contains)) out.add('${i + 1}');
      }
    }
    if (L0Data.bundles.isNotEmpty) await p.setStringList('l0_bundles_v1', out.toList());
    return out;
  }
  static Future<void> setKnown(Set<String> s) async {
    await (await Prefs.getInstance()).setStringList('l0_known_v1', s.toList());
    await Achieve.touch();
  }
  static Future<void> markDay(int day) async {
    final s = await days()..add('$day');
    await (await Prefs.getInstance()).setStringList('l0_bundles_v1', s.toList());
    await Achieve.touch();
  }
}

class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<L0Item>? _all;
  List<L0Place> _places = const [];
  Set<String> _known = {}, _days = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final places = await L0Place.load();
    final k = await L0Progress.known(), d = await L0Progress.days();
    if (!mounted) return;
    setState(() {
      _all = all;
      _places = places;
      _known = k;
      _days = d;
    });
  }

  Future<void> _open(int d) async {
    await openPane(context, (_) => L0DayScreen(day: d));
    _load();
  }

  /// 핀을 누르면 그 장소의 묶음 — 하나면 바로 열고, 여럿이면 고르는 창.
  Future<void> _openPlace(L0Place p) async {
    final ds = [for (var i = 0; i < L0Data.bundles.length; i++) if (L0Data.bundles[i].place == p.id) i + 1];
    if (ds.isEmpty) return;
    if (ds.length == 1) return _open(ds.first);
    final d = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${p.emoji} ${tr(p.name)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.sumi)),
          const SizedBox(height: 6),
          for (final d in ds)
            ListTile(
              title: Text(L0Data.title(d), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(trf('새 문장 {0}개', [L0Data.bundles[d - 1].ids.length]), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              trailing: _days.contains('$d') ? const Icon(Icons.check_circle, color: AppColors.matcha) : const Icon(Icons.chevron_right, color: AppColors.muted),
              onTap: () => Navigator.pop(c, d),
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (d != null) await _open(d);
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('자주 쓰는 문장'))),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)), children: [
              Text(trf('프랑스어 화자가 정말 많이 쓰는 문장 {0}개. 동네 지도의 장소마다 상황별로 12문장 안팎씩 묶었어요. 둘째 묶음부터는 먼저 지금까지 배운 문장을 다시 말해 봐요.', [all.length]),
                  style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5)),
              const SizedBox(height: 10),
              // L0 상황 지도(uk 12-13) — 핀 = 장소, 숫자 = 끝낸 묶음/전체
              if (_places.isNotEmpty && L0Data.bundles.isNotEmpty) ...[
                L0PlaceMap(
                  places: _places,
                  done: {
                    for (final p in _places)
                      p.id: [for (var i = 0; i < L0Data.bundles.length; i++) if (L0Data.bundles[i].place == p.id && _days.contains('${i + 1}')) i].length,
                  },
                  total: {for (final p in _places) p.id: L0Data.bundles.where((b) => b.place == p.id).length},
                  onTap: _openPlace,
                ),
                const SizedBox(height: 12),
              ],
              _Meter(label: tr('말할 수 있는 문장'), pct: L0Data.rate(_known, all), sub: '${all.where((x) => _known.contains(x.id)).length}/${all.length}'),
              const SizedBox(height: 14),
              for (var d = 1; d <= L0Data.dayCount(all); d++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: AppColors.washi,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
                    child: ListTile(
                      key: ValueKey('l0-day-$d'),
                      title: Text(L0Data.title(d), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.sumi)),
                      subtitle: Text(
                          d == 1 ? trf('새 문장 {0}개', [L0Data.newOf(all, d).length]) : trf('누적 복습 {0}문장 · 새 문장 {1}개', [L0Data.reviewOf(all, d).length, L0Data.newOf(all, d).length]),
                          style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      trailing: _days.contains('$d') ? const Icon(Icons.check_circle, color: AppColors.matcha) : const Icon(Icons.chevron_right, color: AppColors.muted),
                      onTap: () => _open(d),
                    ),
                  ),
                ),
            ]),
    );
  }
}

class _Meter extends StatelessWidget {
  final String label, sub;
  final int pct;
  const _Meter({required this.label, required this.pct, required this.sub});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.sumi))),
            Text('$pct%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.beni)),
            const SizedBox(width: 6),
            Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: pct / 100, minHeight: 8, color: AppColors.beni, backgroundColor: AppColors.line)),
        ]),
      );
}

/// 하루치 — (2일차부터) 누적 복습 → 새 문장 20개.
class L0DayScreen extends StatefulWidget {
  final int day;
  const L0DayScreen({super.key, required this.day});
  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  List<L0Item>? _all;

  @override
  void initState() {
    super.initState();
    Usage.l0Day(widget.day);
    L0Data.load().then((a) {
      if (mounted) setState(() => _all = a);
    });
    L0Progress.markDay(widget.day);
  }

  @override
  Widget build(BuildContext context) {
    final all = _all, d = widget.day;
    if (all == null) return const Scaffold(backgroundColor: AppColors.washi, body: Center(child: CircularProgressIndicator()));
    final prev = L0Data.reviewOf(all, d), items = L0Data.newOf(all, d);
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(L0Data.title(d)), actions: const [KoReadingToggleAction()]),
      body: ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)), children: [
        if (prev.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(tr('먼저 누적 복습'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
              const SizedBox(height: 4),
              Text(L0Data.message(d), style: const TextStyle(fontSize: 12.5, color: AppColors.sumiLight, height: 1.45)),
              const SizedBox(height: 10),
              FilledButton(
                key: const ValueKey('l0-review'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.beni, minimumSize: const Size.fromHeight(46)),
                onPressed: () => openFull(context, (_) => L0ReviewScreen(items: prev)),
                child: Text(trf('지금까지 배운 {0}문장 다시 말해 보기', [prev.length])),
              ),
            ]),
          ),
          const SizedBox(height: 16),
        ],
        Text(trf('새 문장 {0}개', [items.length]), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.muted)),
        const SizedBox(height: 8),
        for (final x in items) _SentenceCard(item: x),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => openFull(context, (_) => L0ReviewScreen(items: items)),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46), foregroundColor: AppColors.beni, side: const BorderSide(color: AppColors.beni)),
          child: Text(tr('오늘 문장 말해 보기')),
        ),
      ]),
    );
  }
}

class _SentenceCard extends StatelessWidget {
  final L0Item item;
  const _SentenceCard({required this.item});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        decoration: BoxDecoration(color: AppColors.washi, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line), boxShadow: kCardShadow),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.fr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.3)),
              if (item.rd.isNotEmpty) KoReadingText(item.rd, style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight)),
              Text(item.ko, style: const TextStyle(fontSize: 13, color: AppColors.ai, fontWeight: FontWeight.w600)),
            ]),
          ),
          IconButton(tooltip: tr('듣기'), icon: const Icon(Icons.volume_up, color: AppColors.beni), onPressed: () => speakSentence(item.fr)),
        ]),
      );
}

/// 누적 복습 — 뜻을 보고 말해 본 뒤 뒤집고, 아는 문장만 체크. 언제든 「달성률 보기」로 끝낸다.
class L0ReviewScreen extends StatefulWidget {
  final List<L0Item> items;
  const L0ReviewScreen({super.key, required this.items});
  @override
  State<L0ReviewScreen> createState() => _L0ReviewScreenState();
}

class _L0ReviewScreenState extends State<L0ReviewScreen> {
  int _i = 0;
  bool _open = false;
  final Set<String> _yes = {}, _seen = {};
  List<String>? _cheer;
  int _pct = 0;

  Future<void> _answer(bool know) async {
    final x = widget.items[_i];
    _seen.add(x.id);
    if (know) _yes.add(x.id);
    if (_i + 1 >= widget.items.length) return _finish();
    setState(() {
      _i++;
      _open = false;
    });
  }

  Future<void> _finish() async {
    if (_seen.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final known = await L0Progress.known();
    known
      ..removeAll(_seen.difference(_yes))
      ..addAll(_yes);
    await L0Progress.setKnown(known);
    final pct = (_yes.length * 100 / _seen.length).round();
    final cheer = await L0Cheer.record(pct);
    if (!mounted) return;
    setState(() {
      _pct = pct;
      _cheer = cheer;
    });
  }

  @override
  void dispose() {
    DialogueAudio.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cheer = _cheer;
    if (cheer != null) {
      return Scaffold(
        backgroundColor: AppColors.washi,
        appBar: AppBar(title: Text(tr('달성률'))),
        body: Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + bottomInset(context)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Meter(label: tr('이번 복습'), pct: _pct, sub: '${_yes.length}/${_seen.length}'),
            const SizedBox(height: 16),
            for (final c in cheer) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(c, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi, height: 1.45))),
            const Spacer(),
            FilledButton(
              key: const ValueKey('l0-done'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.beni, minimumSize: const Size.fromHeight(48)),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('닫기')),
            ),
          ]),
        ),
      );
    }
    final x = widget.items[_i];
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text('${_i + 1} / ${widget.items.length}'), actions: const [KoReadingToggleAction()]),
      body: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset(context)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: InkWell(
              key: const ValueKey('l0-card'),
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() => _open = true);
                speakSentence(x.fr);
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
                alignment: Alignment.center,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(x.ko, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.4)),
                  const SizedBox(height: 18),
                  if (!_open)
                    Text(tr('프랑스어로 말해 본 뒤 눌러서 확인해요'), style: const TextStyle(fontSize: 12.5, color: AppColors.muted))
                  else ...[
                    Text(x.fr, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.beni, height: 1.3)),
                    if (x.rd.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: KoReadingText(x.rd, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight))),
                  ],
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('l0-no'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: () => _answer(false),
                child: Text(tr('아직이에요')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                key: const ValueKey('l0-yes'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.matcha, minimumSize: const Size.fromHeight(50)),
                onPressed: () => _answer(true),
                child: Text(tr('아는 문장')),
              ),
            ),
          ]),
          TextButton(key: const ValueKey('l0-stop'), onPressed: _finish, child: Text(tr('여기까지 하고 달성률 보기'))),
        ]),
      ),
    );
  }
}
