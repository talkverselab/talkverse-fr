import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/prefs.dart';
import 'achievements.dart';
import 'dialogue_service.dart';

/// 성과 기록·집계 — 일본어앱 `achievement_service.dart`(Grok UXUI 시안 02 §5)를 옮김, 2026-11-02.
///
/// 편 완주(「모든 문장 듣기」 끝까지) · 그림 카드 맞음을 적는 저장소. 저장은 Prefs `achievements_v1`(JSON 하나).
/// 화면은 2026-12-03 부터 베트남어 기준 달성률([Achieve] — 전체 %·갈래 막대·배지·연속 일수)이 이 기록을 읽어 그린다.
class AchievementService {
  AchievementService._();
  static final AchievementService instance = AchievementService._();
  static const _key = 'achievements_v1';

  final Map<String, String> _episodes = {}; // 편 id → 처음 완주한 날(yyyy-mm-dd)
  final Map<String, List<int>> _cards = {}; // 편 id → [맞음, 전체] (마지막 세션)
  final Map<String, Map<String, int>> _daily = {}; // 날짜 → {episodes, cards}
  final ValueNotifier<int> changes = ValueNotifier(0);
  bool _loaded = false;

  String get today => _ymd(DateTime.now());
  static String _ymd(DateTime t) => '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  Future<void> load() async {
    if (_loaded) return;
    try {
      final raw = (await Prefs.getInstance()).getString(_key);
      if (raw != null) {
        final j = json.decode(raw) as Map<String, dynamic>;
        (j['episodes'] as Map<String, dynamic>? ?? {}).forEach((k, v) => _episodes[k] = v.toString());
        (j['cards'] as Map<String, dynamic>? ?? {}).forEach((k, v) => _cards[k] = (v as List).cast<int>());
        (j['daily'] as Map<String, dynamic>? ?? {}).forEach((k, v) => _daily[k] = (v as Map).map((a, b) => MapEntry(a.toString(), (b as num).toInt())));
      }
    } catch (e) {
      debugPrint('Achievement: load 실패 $e');
    }
    _loaded = true;
  }

  Future<void> _save() async {
    changes.value++;
    final data = json.encode({'episodes': _episodes, 'cards': _cards, 'daily': _daily});
    (await Prefs.getInstance()).setString(_key, data);
  }

  void _bump(String what, [int n = 1]) {
    final d = _daily.putIfAbsent(today, () => {});
    d[what] = (d[what] ?? 0) + n;
  }

  /// 편을 끝까지 들었다. 처음 완주한 날만 기록(반복 횟수는 세지 않는다).
  Future<bool> markEpisodeDone(String id) async {
    await load();
    final first = !_episodes.containsKey(id);
    if (first) {
      _episodes[id] = today;
      _bump('episodes');
      await _save();
    }
    await Achieve.touch(); // 다시 들은 날도 공부한 날
    return first;
  }

  /// 그림 카드 세션 결과(편별 마지막 세션).
  Future<void> markCards(String episodeId, int right, int total) async {
    await load();
    _cards[episodeId] = [right, total];
    _bump('cards', right);
    await _save();
    await Achieve.touch();
  }

  bool isDone(String id) => _episodes.containsKey(id);
  int get episodesDone => _episodes.length;
  List<int>? cardsOf(String id) => _cards[id];

  (int, int) progress({required String island, required String region}) {
    final all = DialogueService.instance.list(region: region, island: island);
    final done = all.where((d) => _episodes.containsKey(d.id)).length;
    return (done, all.length);
  }

  /// 기록이 있는 날(yyyy-mm-dd) — 달성률의 「공부한 날」·연속 일수에 더한다.
  Set<String> get activeDays => _daily.keys.toSet();
}
