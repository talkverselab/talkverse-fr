import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:french_universe/core/cliff.dart';
import 'package:french_universe/screens/about_screen.dart';
import 'package:french_universe/screens/word_freq_screen.dart';
import 'package:french_universe/services/word_service.dart';

/// 비속어는 단어 카드·목록·퀴즈 어디에도 나오지 않는다(사용자 결정 2026-12-26, 12세 기준).
const _banned = [
  'putain', 'merde', 'foutre', 'foutu', 'con', 'connerie', 'connard', 'bordel', 'pute', 'chier', //
  'salaud', 'salope', 'salopard', 'saloperie', 'enfoiré', 'enculer', 'bite', 'déconner', 'garce', 'bâtard', //
  'pisser', 'crétin', 'abruti', 'débile', 'taré', 'imbécile', 'péter', 'dégueulasse',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('정한 낱말은 단어장·레마 찾기에 없고 보통 뜻이 있는 말은 남는다', () async {
    final w = WordService.instance;
    await w.ensureLoaded();
    final words = w.all.map((e) => e.word).toSet();
    expect(words.intersection(_banned.toSet()), isEmpty);
    expect(await w.byLemmas([..._banned, 'être']), {'être': isNotNull});
    expect(words, containsAll(['baiser', 'crever']));
  });

  testWidgets('절벽 단어 화면 — 비속어 칸이 없다', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() => WordService.instance.ensureLoaded());
    t.view.physicalSize = const Size(1200, 60000); // 2,000어가 한 번에 다 그려지는 높이
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: WordFreqScreen()));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump();
    await t.pump();
    final inCap = WordService.instance.all.where((e) => e.rank >= 1 && e.rank <= kWordCap).toList();
    expect(find.text(inCap.first.word), findsWidgets);
    expect(find.text(inCap.last.word), findsWidgets); // 끝까지 그려졌는지
    for (final b in _banned) {
      expect(find.text(b), findsNothing, reason: b);
    }
    expect(find.text('제외 — 비속어'), findsNothing);
  });

  testWidgets('앱 소개 구간표 — 개수는 실제로 나오는 낱말 수', (t) async {
    await t.runAsync(() => WordService.instance.ensureLoaded());
    t.view.physicalSize = const Size(1200, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: AboutScreen()));
    await t.pump();
    for (final n in [39, 158, 511, 211, 303, 750]) {
      expect(find.text('$n어'), findsOneWidget, reason: '$n');
    }
  });
}
