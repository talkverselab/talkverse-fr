import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:french_universe/core/prefs.dart';
import 'package:french_universe/data/db/app_database.dart';
import 'package:french_universe/data/db/seed_loader.dart';

/// 자료 번호가 바뀌어 다시 채워도 학습 기록은 같은 문장·동사에 남는다(사용자 결정 2026-12-26).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late Prefs prefs;
  late SeedLoader seed;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await Prefs.getInstance();
    for (final k in prefs.getKeys()) {
      await prefs.remove(k); // Prefs 는 한 번 만든 것을 계속 쓴다
    }
    db = AppDatabase.forTesting(NativeDatabase.memory());
    seed = SeedLoader(db);
    await seed.seedIfNeeded();
  });
  tearDown(() => db.close());

  final when = DateTime(2026, 11, 1);
  Future<TurnRow> study(int i) async {
    final t = (await db.select(db.turns).get())[i];
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(
          turnId: Value(t.id),
          learned: const Value(true),
          favorite: const Value(true),
          lastReviewed: Value(when),
          reviewCount: const Value(5),
        ));
    await prefs.setInt(SeedLoader.speakKey(t.id), 3);
    return t;
  }

  test('문장 카드·말하기 점수·아는 동사가 다시 채운 뒤에도 남는다', () async {
    final before = await db.select(db.turns).get();
    final t = await study(3);
    const verb = 'être'; // 프랑스어 동사 자료는 아직 비어 있다 — 기록이 원형에 묶여 남는지만 본다
    await db.into(db.verbProgress).insert(VerbProgressCompanion.insert(infinitive: verb, known: const Value(true)));

    for (var round = 0; round < 2; round++) {
      await prefs.setInt('db_version', -1);
      await seed.seedIfNeeded();
    }

    final after = await db.select(db.turns).get();
    expect(after.length, before.length);
    final same = after.singleWhere((r) => r.level == t.level && r.episodeId == t.episodeId && r.num == t.num);
    expect(same.id, isNot(t.id)); // id 는 새로 매겨진다 — 그래도 기록이 따라와야 한다
    final p = (await db.select(db.userProgress).get()).single;
    expect((p.turnId, p.learned, p.favorite, p.reviewCount, p.lastReviewed), (same.id, true, true, 5, when));
    expect({for (final k in prefs.getKeys()) if (k.startsWith('speak_best_')) k: prefs.getInt(k)}, {SeedLoader.speakKey(same.id): 3});
    expect((await db.select(db.verbProgress).get()).single.infinitive, verb);
  });

  test('없어진 문장의 기록만 버린다', () async {
    final kept = await study(3);
    final gone = await db.into(db.turns).insert(TurnsCompanion.insert(level: 'L1', episodeId: const Value('gone'), num: 1, speaker: 'A', es: 'x'));
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(turnId: Value(gone), learned: const Value(true)));
    await prefs.setInt(SeedLoader.speakKey(gone), 2);
    await prefs.setInt('db_version', -1);
    await seed.seedIfNeeded();
    final p = (await db.select(db.userProgress).get()).single;
    final t = (await db.select(db.turns).get()).singleWhere((r) => r.id == p.turnId);
    expect((t.episodeId, t.num), (kept.episodeId, kept.num));
    expect(prefs.getInt(SeedLoader.speakKey(gone)), isNull);
  });

  test('중간에 실패하면 전부 되돌아가고 다음에 다시 한다', () async {
    final t = await study(3);
    // 마지막 단계(기록 되붙이기)에서 실패하게 만든다
    await db.customStatement("CREATE TRIGGER boom BEFORE INSERT ON user_progress BEGIN SELECT RAISE(ABORT, 'boom'); END");
    await prefs.setInt('db_version', -1);
    await expectLater(seed.seedIfNeeded(), throwsA(anything));
    expect((await db.select(db.userProgress).get()).single.turnId, t.id);
    expect((await db.select(db.turns).get()).any((r) => r.id == t.id), isTrue);
    expect(prefs.getInt(SeedLoader.speakKey(t.id)), 3);
    expect(prefs.getInt('db_version'), -1);

    await db.customStatement('DROP TRIGGER boom');
    await seed.seedIfNeeded();
    final p = (await db.select(db.userProgress).get()).single;
    expect(p.reviewCount, 5);
    expect(prefs.getInt(SeedLoader.speakKey(p.turnId)), 3);
  });
}
