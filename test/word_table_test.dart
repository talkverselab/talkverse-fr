import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/prefs.dart';
import 'package:french_universe/core/ui_lang.dart';
import 'package:french_universe/services/memorized_store.dart';
import 'package:french_universe/services/word_service.dart';
import 'package:french_universe/widgets/lemma_chips.dart';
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

  test('뜻이 바뀌거나 글자가 같은 말과 가른 낱말은 20개 언어 번역이 모두 있다', () {
    final csv = File('assets/data/vocab/lemmas_fr.csv').readAsStringSync();
    final dirs = Directory('data/i18n/content_tr').listSync().whereType<Directory>().toList();
    expect(dirs, hasLength(20));
    for (final n in ['28', '29', '30', '31']) {
      final keys = [for (final x in json.decode(File('data/i18n/content_chunks/$n.json').readAsStringSync()) as List) x['ko'] as String];
      for (final k in keys) {
        final [ko, ...word] = k.split('@'); // 「뜻@낱말」
        expect(csv, contains(word.isEmpty ? ',$ko,' : ',${word.single},,$ko,'));
      }
      for (final d in dirs) {
        final tr = json.decode(File('${d.path}/$n.json').readAsStringSync()) as Map;
        for (final k in keys) {
          expect('${tr[k] ?? ''}', isNotEmpty, reason: '${d.path} $k');
        }
      }
    }
  });

  test('글자가 같은 다른 말과 뜻 열쇠를 함께 쓰지 않는다', () async {
    final w = WordService.instance;
    await w.ensureLoaded();
    final ko = {for (final e in w.all) e.word: e.ko};
    for (final (a, b) in [('dent', 'ce'), ('oiseau', 'nouveau'), ('navire', 'ventre'), ('lune', 'mois'), ('épée', 'couteau'), ('taille', 'clé'), ('lâcher', 'mettre'), ('défendre', 'garder'), ('soupçonner', 'douter')]) {
      expect(ko[a], isNotNull);
      expect(ko[a], isNot(ko[b]), reason: '$a · $b');
    }
    expect({'이', '새', '배', '달', '개', '표', '종', '키', '해'}.intersection(ko.values.toSet()), isEmpty);
  });

  test('한국어 뜻이 같은 낱말은 낱말마다 제 번역이 먼저 나온다', () {
    addTearDown(() => UiLang.setWordsForTest('ko', const {}));
    UiLang.setWordsForTest('en', const {'말하다': 'to say · to speak', '말하다@parler': 'to speak'});
    expect(UiLang.trWord('말하다', 'parler'), 'to speak');
    expect(UiLang.trWord('말하다', 'dire'), 'to say · to speak');
    expect(shortGloss('말하다', 'parler'), 'to speak');
  });

  test('칩의 짧은 뜻은 첫 뜻만', () {
    expect(shortGloss('양심 · 의식'), '양심');
    expect(shortGloss('시간, 날씨'), '시간');
  });
}
