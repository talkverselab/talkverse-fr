import 'package:flutter/foundation.dart';

import '../core/cliff.dart';
import '../core/l10n.dart';
import '../core/prefs.dart';
import '../embed.dart' show appDb;
import '../screens/grammar_lesson_screen.dart' show GrammarLesson;
import '../screens/l0_course_screen.dart' show L0Data, L0Item, L0Progress;
import '../screens/sense_course_screen.dart' show SenseCourse;
import 'achievement_service.dart';
import 'dialogue_service.dart';
import 'fr_phonetics.dart';
import 'word_service.dart';
import '../data/db/seed_loader.dart';

/// 한 갈래의 달성률 — 한 것 / 전체.
class AchArea {
  final String key, emoji, title, unit;
  final int done, total;

  /// [unit] = 「한 것 / 전체」 문구 틀(`{0} / {1}편` 꼴, 사전 키).
  const AchArea(this.key, this.emoji, this.title, this.done, this.total, this.unit);
  String get count => trf(unit, [done, total]);
  double get rate => total <= 0 ? 0 : (done / total).clamp(0, 1).toDouble();
  int get pct => (rate * 100).round();
  bool get complete => total > 0 && done >= total;
}

class AchBadge {
  final String id, emoji, title, how;
  final bool earned;
  const AchBadge(this.id, this.emoji, this.title, this.how, this.earned);
}

/// 배지 판정에 쓰는 숫자 — 갈래 목록과 함께 [Achieve.badgesFor] 에 넘긴다(규칙을 저장소 없이 시험할 수 있게).
class AchCounts {
  final int alphaSeen, senseDone, l0Days, l0Known, dlgDone, dlgAll, grammarDone, speakPassed, cliffWords, streak;
  const AchCounts({this.alphaSeen = 0, this.senseDone = 0, this.l0Days = 0, this.l0Known = 0, this.dlgDone = 0, this.dlgAll = 0, this.grammarDone = 0, this.speakPassed = 0, this.cliffWords = 0, this.streak = 0});
}

class AchSnapshot {
  final List<AchArea> areas;
  final List<AchBadge> badges;
  final int streak, studyDays;
  const AchSnapshot(this.areas, this.badges, this.streak, this.studyDays);

  /// 갈래 찾기. `dlg` 는 회화 레벨을 모두 더한 것(홈 메뉴 「회화」 칸용).
  AchArea? area(String key) {
    if (key == 'dlg') {
      final l = areas.where((a) => a.key.startsWith('dlg_'));
      if (l.isEmpty) return null;
      return AchArea('dlg', '💬', tr('회화'), l.fold(0, (s, a) => s + a.done), l.fold(0, (s, a) => s + a.total), '{0} / {1}편');
    }
    for (final a in areas) {
      if (a.key == key) return a;
    }
    return null;
  }

  int get earned => badges.where((b) => b.earned).length;

  /// 전체 달성률 — 갈래마다 같은 무게.
  int get overall => areas.isEmpty ? 0 : (areas.fold<double>(0, (s, a) => s + a.rate) / areas.length * 100).round();
}

/// 달성률과 배지 — 베트남어앱 `achievements.dart`(2026-12-03) 를 프랑스어앱 갈래에 맞춰 옮김(사용자 결정 2026-12-03: 연속 일수 포함).
///
/// 기록은 저마다의 저장소를 그대로 읽는다: 회화 완주 = [AchievementService](`achievements_v1`) · L0 = `l0_days_v1`·`l0_known_v1`
/// · 언어감각 = `sense_course_done` · 문장 말하기 = `speak_best_<턴>` · 동사·문장 카드 = 앱 DB.
/// 저장소가 없던 곳만 여기 [mark] 로 적는다: `ach_alpha`(알파벳과 발음에서 열어 본 칸) · `ach_grammar`(테스트를 끝낸 문법 스텝)
/// · `ach_cliff_word`(퀴즈에서 맞힌 절벽 단어). 공부한 날 = `ach_days`, 받은 배지 = `ach_badges`.
/// 키는 모두 [Prefs] 가 언어 접두(`fr_`)를 붙인다.
class Achieve {
  Achieve._();

  /// 기록이 바뀔 때마다 오른다 — 화면이 이걸 듣고 다시 그린다.
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);

  static String _k(String area) => 'ach_$area';
  static const _kDays = 'ach_days';
  static const _kBadges = 'ach_badges';

  static Future<Set<String>> marks(String area) async => {...?(await Prefs.getInstance()).getStringList(_k(area))};

  static Future<void> mark(String area, String id) async {
    final p = await Prefs.getInstance();
    final s = {...?p.getStringList(_k(area))};
    if (s.add(id)) await p.setStringList(_k(area), s.toList());
    await touch();
  }

  static String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 오늘 공부했음을 적는다 — 어떤 연습이든 한 번 하면 부른다.
  static Future<void> touch({DateTime? now}) async {
    try {
      final p = await Prefs.getInstance();
      final s = {...?p.getStringList(_kDays)};
      if (s.add(dayKey(now ?? DateTime.now()))) await p.setStringList(_kDays, s.toList());
    } catch (_) {}
    tick.value++;
  }

  /// 오늘(오늘 아직 안 했으면 어제)까지 이어진 날 수.
  static int streakOf(Set<String> days, DateTime now) {
    var d = DateTime(now.year, now.month, now.day);
    if (!days.contains(dayKey(d))) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while (days.contains(dayKey(d))) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1); // 달력 날짜로 하루 전(서머타임에도 어긋나지 않게)
    }
    return n;
  }

  static Future<T> _safe<T>(Future<T> Function() f, T fallback) async {
    try {
      return await f();
    } catch (_) {
      return fallback;
    }
  }

  static (int, Future<AchSnapshot>)? _cache;

  /// 같은 기록 상태에서는 한 번만 계산한다(메뉴 칸마다 동그라미가 같은 것을 읽는다).
  static Future<AchSnapshot> cached() {
    final k = Object.hash(tick.value, DialogueService.instance.revision.value, UiLang.code);
    if (_cache?.$1 == k) return _cache!.$2;
    final f = snapshot();
    _cache = (k, f);
    return f;
  }

  /// 앱 DB 에 있는 기록 — (문장 수, 외운 문장 수, 문장 id, 동사 수, 아는 동사 수). 시험에서는 바꿔 끼운다.
  @visibleForTesting
  static Future<(int, int, List<int>, int, int)> Function() dbReader = _readDb;

  static Future<(int, int, List<int>, int, int)> _readDb() async {
    final turns = await appDb.select(appDb.turns).get();
    final ids = {for (final t in turns) t.id};
    final learned = (await appDb.select(appDb.userProgress).get()).where((p) => p.learned && ids.contains(p.turnId)).length;
    final verbs = {for (final v in await appDb.select(appDb.verbs).get()) v.infinitive};
    final known = (await appDb.select(appDb.verbProgress).get()).where((p) => p.known && verbs.contains(p.infinitive)).length;
    return (turns.length, learned, ids.toList(), verbs.length, known);
  }

  /// 알파벳과 발음의 모든 칸(묶음:글자).
  static Set<String> get alphaCells => {
        for (var i = 0; i < kSets.length; i++)
          for (final s in soundsOf(i)) alphaId(i, s.key),
      };
  static String alphaId(int set, String key) => '$set:$key';

  static Future<AchSnapshot> snapshot({DateTime? now}) async {
    final p = await Prefs.getInstance();

    // 알파벳과 발음 — 열어 본 칸
    final alphaAll = alphaCells;
    final alphaSeen = (await marks('alpha')).intersection(alphaAll).length;

    // 언어감각 — 끝낸 회(참고 회는 기록하지 않는다)
    final senseIds = await _safe(
        () async => {for (final x in SenseCourse.flat(await SenseCourse.load())) if (x.$2['kind'] != 'ref') '${x.$2['id']}'}, const <String>{});
    final senseDone = (await _safe(() => SenseCourse.done(), const <String>{})).intersection(senseIds).length;

    // L0 — 본 날, 말할 수 있는 문장
    final l0 = await _safe(() => L0Data.load(), const <L0Item>[]);
    final l0All = L0Data.dayCount(l0);
    final l0Days = (await L0Progress.days()).length.clamp(0, l0All);
    final l0Known = (await L0Progress.known()).length.clamp(0, l0.length);

    // 회화 — 끝까지 들은 편(레벨별)
    final dlg = DialogueService.instance, ach = AchievementService.instance;
    await _safe(() => dlg.ensureLoaded(), null);
    await _safe(() => ach.load(), null);
    int dn(String r) => dlg.list(region: r).where((d) => ach.isDone(d.id)).length;
    final dlgAll = dlg.all.length;
    final dlgDone = dlg.all.where((d) => ach.isDone(d.id)).length;

    // 문법 — 테스트를 끝낸 스텝
    final steps = await _safe(() async => {for (final l in await GrammarLesson.loadAll()) '${l.number}'}, const <String>{});
    final grammarDone = (await marks('grammar')).intersection(steps).length;

    // 절벽 단어 — 퀴즈에서 맞힌 낱말(제외 낱말은 분모에 없다)
    await WordService.instance.ensureLoaded();
    final cliffAll = {for (final w in WordService.instance.all) if (w.rank >= 1 && w.rank <= kLearnEnd) w.word}; // 학습 범위(L0~L4 1,238위)까지 — 2026-12-10
    final cliffWords = (await marks('cliff_word')).map(currentWord).toSet().intersection(cliffAll).length;

    // 앱 DB — 문장 말하기(한 번이라도 통과한 문장) · 문장 카드(외운 문장) · 동사 활용(아는 동사)
    final (turnsAll, turnsLearned, turnIds, verbsAll, verbsKnown) = await _safe(() => dbReader(), (0, 0, const <int>[], 0, 0));
    final speakPassed = turnIds.where((id) => (p.getInt(SeedLoader.speakKey(id)) ?? 0) >= 1).length;

    // 공부한 날 — 여기 적은 날 + 옛 성과 기록(편 완주·그림 카드)의 날짜
    final days = {...?p.getStringList(_kDays), ...ach.activeDays};
    final streak = streakOf(days, now ?? DateTime.now());

    final areas = [
      AchArea('sense', '🧠', tr('언어감각 익히기'), senseDone, senseIds.length, '{0} / {1}회'),
      AchArea('l0', '🗣️', tr('자주 쓰는 문장'), l0Days, l0All, '{0} / {1}묶음'),
      for (final r in dlg.regions)
        AchArea('dlg_$r', '💬', const {'R0', 'R5'}.contains(r) ? tr(DialogueService.levelKo[r] ?? r) : trf('{0} 회화', [DialogueService.levelKo[r] ?? r]), dn(r), dlg.count(r), '{0} / {1}편'),
      AchArea('grammar', '📐', tr('문법'), grammarDone, steps.length, '{0} / {1}스텝'),
      AchArea('cliff', '⛰️', tr('자주 쓰는 단어'), cliffWords, cliffAll.length, '{0} / {1}낱말'),
      AchArea('alpha', '🔤', tr('알파벳과 발음'), alphaSeen, alphaAll.length, '{0} / {1}칸'),
      AchArea('speak', '🎙️', tr('문장 말하기'), speakPassed, turnsAll, '{0} / {1}문장'),
      AchArea('cards', '🃏', tr('문장 카드'), turnsLearned, turnsAll, '{0} / {1}문장'),
      AchArea('verbs', '🔁', tr('동사 활용'), verbsKnown, verbsAll, '{0} / {1}동사'),
    ].where((a) => a.total > 0).toList(); // 내용이 없는 갈래는 줄째 뺀다

    final counts = AchCounts(alphaSeen: alphaSeen, senseDone: senseDone, l0Days: l0Days, l0Known: l0Known, dlgDone: dlgDone, dlgAll: dlgAll, grammarDone: grammarDone, speakPassed: speakPassed, cliffWords: cliffWords, streak: streak);
    // 한 번 받은 배지는 남는다(연속 일수가 끊겨도) — 받은 것을 적어 둔다
    final kept = {...?p.getStringList(_kBadges)};
    final badges = badgesFor(areas, counts, kept: kept);
    final nowEarned = {for (final b in badges) if (b.earned) b.id};
    if (!kept.containsAll(nowEarned)) await p.setStringList(_kBadges, {...kept, ...nowEarned}.toList());
    return AchSnapshot(areas, badges, streak, days.length);
  }

  /// 배지 20개의 규칙. [kept] = 이미 받은 배지(받은 것은 조건이 풀려도 남는다).
  static List<AchBadge> badgesFor(List<AchArea> areas, AchCounts c, {Set<String> kept = const {}}) {
    bool has(String k) => areas.any((a) => a.key == k && a.complete);
    final l0All = areas.where((a) => a.key == 'l0').firstOrNull?.total ?? 0;
    AchBadge b(String id, String emoji, String title, String how, bool ok) => AchBadge(id, emoji, title, how, ok || kept.contains(id));
    return [
      b('alpha', '🔤', tr('소리 박사'), tr('알파벳과 발음의 칸을 모두 열어 보기'), has('alpha')),
      b('sense1', '🧠', tr('감각의 시작'), tr('언어감각 한 회 끝내기'), c.senseDone >= 1),
      b('sense', '🎓', tr('언어감각 완주'), tr('언어감각을 모두 끝내기'), has('sense')),
      b('l0d1', '🌱', tr('L0 첫날'), tr('L0 첫날 문장 보기'), c.l0Days >= 1),
      b('l0half', '🌿', tr('자주 쓰는 문장 절반'), tr('자주 쓰는 문장 묶음을 절반 보기'), l0All > 0 && c.l0Days * 2 >= l0All),
      b('l0', '🌳', tr('L0 완주'), tr('L0 문장을 끝까지 보기'), has('l0')),
      b('l0k100', '💯', tr('문장 100개'), tr('말할 수 있는 L0 문장 100개'), c.l0Known >= 100),
      b('dlg1', '💬', tr('첫 회화'), tr('회화 한 편 끝까지 듣기'), c.dlgDone >= 1),
      b('dlg10', '🗨️', tr('회화 10편'), tr('회화 10편 끝까지 듣기'), c.dlgDone >= 10),
      b('dlg30', '📚', tr('회화 30편'), tr('회화 30편 끝까지 듣기'), c.dlgDone >= 30),
      b('dlgL1', '🥉', tr('L1 정복'), tr('L1 회화를 모두 듣기'), has('dlg_R1')),
      b('dlgAll', '🏆', tr('회화 정복'), tr('회화를 모두 듣기'), c.dlgAll > 0 && c.dlgDone >= c.dlgAll),
      b('gram1', '📐', tr('첫 문법'), tr('문법 테스트 한 스텝 끝내기'), c.grammarDone >= 1),
      b('speak1', '🎉', tr('첫 말하기'), tr('문장 말하기에서 한 문장 통과하기'), c.speakPassed >= 1),
      b('cliff20', '⛰️', tr('낱말 20개'), tr('자주 쓰는 단어 퀴즈에서 낱말 20개 맞히기'), c.cliffWords >= 20),
      b('cliff200', '🏔️', tr('낱말 200개'), tr('자주 쓰는 단어 퀴즈에서 낱말 200개 맞히기'), c.cliffWords >= 200),
      b('streak3', '✨', tr('3일 연속'), tr('3일 이어서 공부하기'), c.streak >= 3),
      b('streak7', '🔥', tr('7일 연속'), tr('7일 이어서 공부하기'), c.streak >= 7),
      b('streak30', '🌟', tr('30일 연속'), tr('30일 이어서 공부하기'), c.streak >= 30),
      b('all', '👑', tr('프랑스어 유니버스'), tr('모든 갈래를 100% 채우기'), areas.isNotEmpty && areas.every((a) => a.complete)),
    ];
  }
}
