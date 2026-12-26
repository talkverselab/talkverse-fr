import 'package:csv/csv.dart';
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
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(File('assets/data/vocab/lemmas_fr.csv').readAsStringSync());
    final table = {for (final r in rows.skip(1)) if (r.length > 3) '${r[1]}': '${r[3]}'};
    // 32 에서 뜻을 넓힌 낱말 — 옛 뜻 열쇠는 깔린 앱이 쓰므로 묶음에 남아 있다
    final widened = {for (final x in json.decode(File('data/i18n/content_chunks/32.json').readAsStringSync()) as List) x['fr'] as String};
    // 33·34 에서 뜻을 다시 고친 낱말(crever·ficher·date·maîtresse·violer·buter)
    const last = ['33', '34'];
    final again = {
      for (final n in last)
        for (final x in json.decode(File('data/i18n/content_chunks/$n.json').readAsStringSync()) as List) x['fr'] as String: x['ko'] as String
    };
    again.forEach((w, ko) => expect(table[w], ko));
    final dirs = Directory('data/i18n/content_tr').listSync().whereType<Directory>().toList();
    expect(dirs, hasLength(20));
    for (final n in ['28', '29', '30', '31', '32', ...last]) {
      final keys = [
        for (final x in json.decode(File('data/i18n/content_chunks/$n.json').readAsStringSync()) as List)
          if (last.contains(n) || !again.containsKey(x['fr'])) x['ko'] as String
      ];
      for (final k in keys) {
        final [ko, ...word] = k.split('@'); // 「뜻@낱말」
        if (word.isNotEmpty) {
          if (!widened.contains(word.single)) expect(table[word.single], ko);
        } else if (n == '32') {
          expect(table.values, contains(ko));
        }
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

  test('회화 낱말 칩은 문장에 있는 글자이고 조각이나 활용형이 기본형이 아니다', () {
    // 분석기가 기본형으로 잘못 내던 것(2026-12-26 에 751곳 고침)
    const wrong = {'attend', 'cherche', 'donne', 'comprend', 'regarde', 'écoute', 'bouge', 'parle', 'parl', 'monte', 'quell', 'arrête', 'bel', 'laisse', 'avai', 'mienne', 'tai', 'as', 'pop', 'ta'};
    void walk(Object? o, String path) {
      if (o is List) {
        for (final x in o) {
          walk(x, path);
        }
      } else if (o is Map) {
        final fr = '${o['fr'] ?? ''}'.toLowerCase();
        for (final l in o['lemmas'] as List? ?? const []) {
          final [surface, base, ...] = [for (final x in l as List) '$x'];
          expect(fr, contains(surface.toLowerCase()), reason: '$path $l');
          expect(base.startsWith('-') || RegExp("^[a-z]['’]\$").hasMatch(base) || wrong.contains(base), isFalse, reason: '$path $l');
        }
        for (final x in o.values) {
          walk(x, path);
        }
      }
    }

    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      walk(json.decode(f.readAsStringSync()), f.path);
    }
  });
}
