import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:french_universe/core/cliff.dart';
import 'package:french_universe/screens/word_freq_screen.dart';
import 'package:french_universe/services/word_service.dart';

/// 비속어는 숨기지 않고 「제외 — 비속어」로 보여 준다(베트남어 기준 2026-12-03) — 목록에만, 학습 쪽에는 없음.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('제외 낱말은 따로 실리고 가르치는 단어·레마 찾기에는 없다', () async {
    final w = WordService.instance;
    await w.ensureLoaded();
    final ex = w.excluded;
    expect(ex.map((e) => e.word), containsAll(['merde', 'putain', 'con']));
    expect(ex.every((e) => e.excluded && e.ko.isEmpty && isExcludedWord(e.word)), isTrue);
    final teach = w.all.map((e) => e.word).toSet();
    for (final e in ex) {
      expect(teach, isNot(contains(e.word)));
    }
    expect(w.all.any((e) => e.excluded), isFalse);
    expect(await w.byLemmas(['merde', 'être']), {'être': isNotNull});
    // 분모는 그대로: 2,000위 안 가르치는 단어 + 제외 낱말 = 2,000
    final inCap = w.all.where((e) => e.rank >= 1 && e.rank <= kWordCap).length;
    final exCap = ex.where((e) => e.rank >= 1 && e.rank <= kWordCap).length;
    expect(exCap, greaterThan(0));
    expect(inCap + exCap, lessThanOrEqualTo(kWordCap));
  });

  test('묶음 — 제외 낱말은 20어에 세지 않고 앞 묶음에 붙는다', () {
    final items = [for (var i = 1; i <= 45; i++) i];
    bool ex(int i) => i == 5 || i == 21 || i == 45;
    final units = chunkTeachable<int>(items, ex, 20);
    expect(units.length, 3);
    expect(units[0].where((i) => !ex(i)).length, 20);
    expect(units[0].last, 22); // 20번째 가르치는 낱말 = 22 (5·21 제외)
    expect(units[1].first, 23);
    expect(units[1].where((i) => !ex(i)).length, 20);
    expect(units[2], [43, 44, 45]);
    // 제외 낱말을 숨기던 때의 묶음과 같은 구성
    final old = chunkTeachable<int>(items.where((i) => !ex(i)).toList(), (_) => false, 20);
    expect([for (final u in units) u.where((i) => !ex(i)).toList()], old);
  });

  testWidgets('절벽 단어 화면 — 제외 낱말은 표시가 붙고 눌러도 아무 일이 없다', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() => WordService.instance.ensureLoaded());
    t.view.physicalSize = const Size(1200, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: WordFreqScreen()));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump();
    await t.pump();
    final tile = find.byKey(const ValueKey('word-excluded-merde'));
    await t.scrollUntilVisible(tile, 600, scrollable: find.byType(Scrollable).last);
    expect(tile, findsOneWidget);
    expect(find.descendant(of: tile, matching: find.text('제외 — 비속어')), findsOneWidget);
    expect(find.descendant(of: tile, matching: find.byType(InkWell)), findsNothing);
  });
}
