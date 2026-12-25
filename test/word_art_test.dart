import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/services/art_service.dart';

void main() {
  test('낱말 그림 — 낱말이 정확히 맞을 때만, 순위가 같은 다른 낱말의 그림은 붙이지 않는다', () async {
    final art = ArtService.instance
      ..setForTest(json.encode({
        'base': 'https://x/art/',
        'items': [
          {'word': 'baguette', 'rank': 1, 'key_512': 'b.webp'},
          {'word': 'sur', 'rank': 16, 'key_512': 's.webp'},
        ],
      }));
    expect(await art.urlFor('baguette'), 'https://x/art/b.webp');
    expect(await art.urlFor('le'), isNull); // 단어장 1위
    expect(await art.urlFor('sûr'), isNull); // 악센트가 다르면 다른 낱말
    expect(art.urlForSync('le'), isNull);
  });
}
