import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:french_universe/core/cliff.dart';
import 'package:french_universe/screens/word_quiz_screen.dart';

void main() {
  test('철자 틀린 보기 — 악센트를 바꾸고 겹자음을 줄인다, 실제 단어는 뺀다', () {
    final m = frenchMisspellings('café', {'cafe'});
    expect(m, containsAll(['cafè', 'cafê']));
    expect(m, isNot(contains('cafe')));
    expect(frenchMisspellings('appeler', {}), contains('apeler'));
  });

  test('뜻이 하나라도 겹치는 낱말은 보기로 내지 않는다', () {
    expect(glossSenses('찾다 · 구하다'), {'찾다', '구하다'});
    expect(glossSenses('발이 걸리다 · 부딪히다 (buter contre)'), {'발이 걸리다', '부딪히다'});
    expect(glossSenses('To look for; to seek'), {'to look for', 'to seek'});
    expect(glossSenses('(접속사)'), {'(접속사)'});
    const w = GQWord('chercher', '', '찾다 · 구하다');
    final got = wrongGlosses(w, const [w, GQWord('trouver', '', '찾다'), GQWord('sauver', '', '구하다 (목숨을)'), GQWord('manger', '', '먹다'), GQWord('bouffer', '', '먹다')]);
    expect(got, ['먹다']);
  });

  test('실제 낱말표 — 구간마다 어느 낱말이든 겹치지 않는 보기가 셋 넘게 남는다', () {
    final rows = File('assets/data/vocab/lemmas_fr.csv').readAsLinesSync().skip(1).where((l) => !l.contains('"')).map((l) => l.split(',')).where((c) => c.length > 6 && c[3].isNotEmpty && int.parse(c[0]) <= kWordCap).toList();
    expect(rows.length, greaterThan(1500));
    for (final col in [3, 4]) {
      final by = <String, List<GQWord>>{};
      for (final c in rows) {
        by.putIfAbsent(regionOf(int.parse(c[0])), () => []).add(GQWord(c[1], '', c[col]));
      }
      for (final pool in by.values) {
        for (final w in pool) {
          expect(wrongGlosses(w, pool).length, greaterThan(3), reason: w.ja);
        }
      }
    }
  });

  testWidgets('뜻 문제 화면에 겹치는 뜻이 나오지 않는다', (t) async {
    SharedPreferences.setMockInitialValues({});
    const words = [GQWord('mot', '', '찾다 · 구하다'), GQWord('motif', '', '찾다'), GQWord('lac', '', '호수'), GQWord('roi', '', '왕'), GQWord('sac', '', '가방')];
    for (var seed = 0; seed < 8; seed++) {
      await t.pumpWidget(MaterialApp(home: WordQuizScreen(key: ValueKey(seed), words: words, seed: seed)));
      await t.pumpAndSettle();
      for (var i = 0; i < words.length; i++) {
        final stem = (t.widget(find.byKey(const ValueKey('gq-stem'))) as dynamic).data as String;
        if (stem == 'mot') expect(find.text('찾다'), findsNothing);
        if (stem == 'motif') expect(find.text('찾다 · 구하다'), findsNothing);
        await t.tap(find.byKey(const ValueKey('gq-opt-0')));
        await t.pump();
        await t.tap(find.byKey(const ValueKey('gq-next')));
        await t.pumpAndSettle();
      }
    }
  });

  testWidgets('10문제를 풀고 끝 화면이 나온다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final words = [for (var i = 0; i < 12; i++) GQWord('mot$i', '', '뜻$i'), const GQWord('café', '', '커피')];
    await t.pumpWidget(MaterialApp(home: WordQuizScreen(words: words, seed: 1)));
    await t.pumpAndSettle();
    for (var i = 0; i < kWordQuizSize; i++) {
      await t.tap(find.byKey(const ValueKey('gq-opt-0')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('gq-next')));
      await t.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('gq-again')), findsOneWidget);
  });
}
