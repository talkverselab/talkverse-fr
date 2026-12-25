import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/prefs.dart';
import 'package:french_universe/services/memorized_store.dart';
import 'package:french_universe/services/word_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 낱말표 고침(2026-12-26) — 철자를 고친 낱말의 회화 연결·학습 기록, 바뀐 뜻의 번역.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('œil 은 한 번만 있고 회화 레마 oeil 도 찾는다', () async {
    final w = WordService.instance;
    await w.ensureLoaded();
    expect(w.all.where((e) => currentWord(e.word) == 'œil').map((e) => (e.word, e.rank)), [('œil', 252)]);
    expect((await w.byLemmas(['oeil', 'œil'])).values.map((e) => e.word), ['œil', 'œil']);
  });

  test('옛 글자로 외운 표시가 새 글자에 남는다', () async {
    SharedPreferences.setMockInitialValues({});
    await (await Prefs.getInstance()).setStringList('memorized_words', ['oeil', 'chat']);
    await MemorizedStore.load();
    expect(MemorizedStore.contains('œil'), isTrue);
    expect(MemorizedStore.contains('chat'), isTrue);
  });

  test('뜻이 바뀐 낱말은 20개 언어 번역이 모두 있다', () {
    final keys = [for (final x in json.decode(File('data/i18n/content_chunks/28.json').readAsStringSync()) as List) x['ko'] as String];
    final csv = File('assets/data/vocab/lemmas_fr.csv').readAsStringSync();
    expect(keys, hasLength(9));
    for (final k in keys) {
      expect(csv, contains(',$k,'));
    }
    final dirs = Directory('data/i18n/content_tr').listSync().whereType<Directory>().toList();
    expect(dirs, hasLength(20));
    for (final d in dirs) {
      final tr = json.decode(File('${d.path}/28.json').readAsStringSync()) as Map;
      for (final k in keys) {
        expect('${tr[k] ?? ''}', isNotEmpty, reason: '${d.path} $k');
      }
    }
  });
}
