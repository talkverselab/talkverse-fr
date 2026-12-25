import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'app_database.dart';
import '../../core/prefs.dart';
import '../../core/embed_env.dart';

class SeedLoader {
  final AppDatabase db;
  SeedLoader(this.db);

  /// 번들 `assets/data/version.json` 의 `db`(업데이트 번호)와 저장된 번호가 다르면 DB 를 전부 다시 채운다(사용자 지시 2026-11-04).
  /// 옛 키(`db_seeded_v2`)는 더 쓰지 않는다 — 데이터를 바꾸면 version.json 의 번호만 올린다.
  static const _kDbVersion = 'db_version';
  Future<void> seedIfNeeded() async {
    final prefs = await Prefs.getInstance();
    final bundled = await bundledVersion();
    if (prefs.getInt(_kDbVersion) == bundled) return;
    // 지우기·다시 넣기·기록 되붙이기를 한 묶음으로 — 중간에 앱이 꺼지면 전부 되돌아가 다음에 다시 한다(2026-12-26).
    final oldSpeak = await db.transaction(() async {
      await _seedWords();
      await _seedVerbs();
      return _seedTurns(prefs);
    });
    await prefs.setInt(_kDbVersion, bundled);
    for (final k in oldSpeak) {
      await prefs.remove(k);
    }
  }

  static Future<int> bundledVersion() async {
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/version.json'))) as Map<String, dynamic>;
      return (j['db'] as num).toInt();
    } catch (_) {
      return 0;
    }
  }

  static String? _s(dynamic v) {
    final t = '$v'.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _seedWords() async {
    final String raw;
    try {
      raw = await rootBundle.loadString(assetPath('assets/data/freq/lang_es_top.csv'));
    } catch (_) {
      return;
    }
    final rows = const CsvToListConverter(eol: '\n').convert(raw);
    final batch = <Insertable<WordRow>>[];
    // header: rank,word,pos,gender,ko,freq,cum_pct,region,cefr
    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 9) continue;
      batch.add(WordsCompanion.insert(
        rank: Value(int.tryParse('${row[0]}') ?? 0),
        word: '${row[1]}',
        pos: Value(_s(row[2])),
        gender: Value(_s(row[3])),
        meaningKo: Value(_s(row[4])),
        freq: Value(double.tryParse('${row[5]}')),
        cumPct: Value(double.tryParse('${row[6]}')),
        region: Value(_s(row[7])),
        cefr: Value(_s(row[8])),
      ));
    }
    await db.delete(db.words).go();
    await db.batch((b) => b.insertAllOnConflictUpdate(db.words, batch));
  }

  Future<void> _seedVerbs() async {
    final Map<String, dynamic> data;
    try {
      final raw = await rootBundle.loadString(assetPath('assets/data/grammar/verbs_core.json'));
      data = json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final verbs = (data['verbs'] as List?) ?? [];
    final batch = <Insertable<VerbRow>>[];
    for (final v in verbs.whereType<Map>()) {
      batch.add(VerbsCompanion.insert(
        infinitive: v['inf'] as String,
        group: v['group'] as String,
        meaningKo: Value(v['ko'] as String?),
        rank: Value(v['rank'] as int?),
        presentJson: Value(v['present'] != null ? json.encode(v['present']) : null),
        preteriteJson: Value(v['preterite'] != null ? json.encode(v['preterite']) : null),
      ));
    }
    await db.delete(db.verbs).go(); // 아는 동사 기록(verb_progress)은 원형에 묶여 있어 그대로 맞는다
    await db.batch((b) => b.insertAllOnConflictUpdate(db.verbs, batch));
  }

  /// L1~L3 전체 턴 시딩. 'episodes' 또는 'dialogues' 키 사용. 반환 = 새 턴으로 옮겨 이제 지워도 되는 옛 말하기 점수 키.
  Future<List<String>> _seedTurns(Prefs prefs) async {
    final batch = <Insertable<TurnRow>>[];
    for (final level in ['L1', 'L2', 'L3']) {
      final Map<String, dynamic> data;
      try {
        final raw = await rootBundle.loadString(assetPath('assets/data/dialogues/$level.json'));
        data = json.decode(raw) as Map<String, dynamic>;
      } catch (_) {
        continue;
      }
      final variety = (data['variety'] as String?) ?? 'es_ES';
      final units = (data['episodes'] as List?) ?? (data['dialogues'] as List?) ?? [];
      for (final ep in units) {
        final epMap = ep as Map<String, dynamic>;
        final epId = epMap['id'] as String?;
        final turns = (epMap['turns'] as List?) ?? [];
        for (final t in turns) {
          final m = t as Map<String, dynamic>;
          batch.add(TurnsCompanion.insert(
            level: level,
            variety: Value(variety),
            episodeId: Value(epId),
            num: m['num'] as int,
            speaker: m['speaker'] as String,
            es: m['es'] as String,
            rd: Value(m['rd'] as String?),
            ko: Value(m['ko'] as String?),
            note: Value(m['note'] as String?),
            tagsJson: Value(m['tags'] != null ? json.encode(m['tags']) : null),
          ));
        }
      }
    }
    if (batch.isEmpty) return const []; // 원고를 못 읽었으면 있던 턴·기록을 그대로 둔다
    // 턴 id 가 새로 매겨지므로 학습 기록(문장 카드·말하기 점수)을 (레벨·편·턴 번호)로 빼 두었다가 새 id 에 되붙인다.
    final oldTurns = await db.select(db.turns).get();
    final progress = {for (final p in await db.select(db.userProgress).get()) p.turnId: p};
    final savedProgress = {for (final t in oldTurns) if (progress[t.id] case final p?) _turnKey(t): p};
    final savedSpeak = {for (final t in oldTurns) if (prefs.getInt(speakKey(t.id)) case final n?) _turnKey(t): n};
    await db.delete(db.userProgress).go();
    await db.delete(db.turns).go();
    await db.batch((b) => b.insertAll(db.turns, batch));

    final rows = <UserProgressCompanion>[];
    final newSpeak = <String>{};
    for (final t in await db.select(db.turns).get()) {
      final key = _turnKey(t); // 없어진 턴의 기록은 여기서 만나지 못해 버려진다
      if (savedProgress[key] case final p?) {
        rows.add(UserProgressCompanion.insert(
          turnId: Value(t.id),
          learned: Value(p.learned),
          favorite: Value(p.favorite),
          lastReviewed: Value(p.lastReviewed),
          reviewCount: Value(p.reviewCount),
        ));
      }
      if (savedSpeak[key] case final n?) {
        await prefs.setInt(speakKey(t.id), n); // 옛 키는 묶음이 끝난 뒤 지운다 — 되돌아가도 점수가 남게
        newSpeak.add(speakKey(t.id));
      }
    }
    await db.batch((b) => b.insertAll(db.userProgress, rows));
    return [for (final t in oldTurns) if (!newSpeak.contains(speakKey(t.id)) && prefs.containsKey(speakKey(t.id))) speakKey(t.id)];
  }

  static String _turnKey(TurnRow t) => '${t.level}/${t.episodeId}/${t.num}';

  /// 말하기 연습에서 통과한 단계 — 턴마다 하나.
  static String speakKey(int turnId) => 'speak_best_$turnId';

  Future<int> turnCount() => db.turns.count().getSingle();
  Future<int> verbCount() => db.verbs.count().getSingle();
  Future<int> wordCount() => db.words.count().getSingle();
}
