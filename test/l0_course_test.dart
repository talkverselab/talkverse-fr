import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:french_universe/screens/l0_course_screen.dart';
import 'package:french_universe/services/content_sync.dart';
import 'package:french_universe/services/dialogue_audio.dart';

/// L0 자주 쓰는 문장 — 자료 모양·하루 묶음·누적 복습 기록(2026-12-02).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final all = L0Data.parse(File('assets/data/sentences/fr_l0_sentences.json').readAsStringSync());

  test('문장마다 id·프랑스어·독음·뜻이 있고 id 가 겹치지 않는다', () {
    expect(all.length, greaterThanOrEqualTo(200));
    expect(all.map((x) => x.id).toSet().length, all.length);
    expect(all.where((x) => x.fr.isEmpty || x.rd.isEmpty || x.ko.isEmpty), isEmpty);
  });

  test('하루 20문장 — 2일차 누적 복습은 앞 20문장', () {
    expect(L0Data.newOf(all, 1).length, 20);
    expect(L0Data.reviewOf(all, 1), isEmpty);
    expect(L0Data.reviewOf(all, 2).map((x) => x.id), L0Data.newOf(all, 1).map((x) => x.id));
    expect(L0Data.dayCount(all), (all.length / 20).ceil());
    expect(L0Data.rate({all[0].id}, all.take(4).toList()), 25);
  });

  test('칭찬 — 처음·연속·고지', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await L0Cheer.record(10, now: DateTime(2026, 12, 2));
    expect(a.length, 2);
    final b = await L0Cheer.record(10, now: DateTime(2026, 12, 3));
    expect(b.single, contains('2'));
  });

  test('녹음 찾기 — 편 id 가 l0_ 로 시작하는 줄을 문장 글자로, 없으면 null(TTS)', () {
    final saved = ContentSync.instance.audioIndex;
    addTearDown(() => ContentSync.instance.audioIndex = saved);
    ContentSync.instance.audioIndex = {
      'l0_day1': {3: {'f': const AudioLine('audio/fr/l0_day1/3_f.mp4', 900, 'Ça va ?')}},
      'r0_x': {1: {'m': const AudioLine('k', 900, 'Merci.')}},
    };
    expect(DialogueAudio.instance.sentenceLine('ça va?')?.key, 'audio/fr/l0_day1/3_f.mp4');
    expect(DialogueAudio.instance.sentenceLine('Merci.'), isNull, reason: '회화 녹음은 쓰지 않는다');
  });

  testWidgets('복습 화면 — 뒤집고 아는 문장을 누르면 달성률과 칭찬', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(MaterialApp(home: L0ReviewScreen(items: all.take(2).toList())));
    expect(find.text(all[0].ko), findsOneWidget);
    expect(find.text(all[0].fr), findsNothing);
    await t.tap(find.byKey(const ValueKey('l0-yes')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-no')));
    await t.pumpAndSettle();
    expect(find.text('50%'), findsOneWidget);
    expect(await L0Progress.known(), {all[0].id});
  });
}
