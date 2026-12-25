import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/ui_lang.dart';
import 'package:french_universe/services/chunk_index_service.dart';

/// 다른 화면 언어에서 뜻·메모·제목이 한국어로 남지 않는다(2026-12-26).
void main() {
  test('메모·제목·뜻은 옮긴 다음에 이어 붙인다', () {
    // 이어 붙인 글은 번역 묶음에 없어 한국어로 남는다 — tr() 없이 끼워 넣은 자리를 찾는다
    final bad = RegExp(r"""Text\(\s*(trf\()?'[^'\n]*\$\{[\w.!]*\.(note|title|ko|how|subtitle)(\s*\?\?[^}]*)?\}""");
    // 아직 자료가 없어 메뉴에서 잠긴 화면
    const skip = {'topic_vocab_screen.dart'};
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || skip.contains(f.uri.pathSegments.last)) continue;
      expect(bad.allMatches(f.readAsStringSync()).map((m) => m[0]), isEmpty, reason: f.path);
    }
  });

  test('청크 검색은 화면 언어로 옮긴 뜻에서도 찾는다', () {
    final svc = ChunkIndexService.instance;
    svc.addForTest(const IndexedSentence('Le pain est bon.', '', '빵이 맛있어.', '', 'female'));
    svc.addForTest(const IndexedSentence('On commence.', '', '시작하자.', '', 'female'));
    addTearDown(() => UiLang.setWordsForTest('ko', const {}, phrases: const {}));

    UiLang.setWordsForTest('en', const {}, phrases: const {'빵이 맛있어.': 'The bread is good.', '시작하자.': "Let's start."});
    expect(svc.search('Bread').single.sentences.single.tl, 'Le pain est bon.');
    expect(svc.search('art'), isEmpty); // start 속의 art 는 아님
    expect(svc.search('pain').first.chunk, 'pain');
    UiLang.setWordsForTest('ja', const {}, phrases: const {'빵이 맛있어.': 'パンがおいしい。'});
    expect(svc.search('パン').single.sentences.single.tl, 'Le pain est bon.');
    UiLang.setWordsForTest('ko', const {});
    expect(svc.search('빵').single.sentences.single.tl, 'Le pain est bon.');
  });
}
