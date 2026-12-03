import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/l10n.dart';

void main() {
  test('한국어일 때는 그대로, 한글이 없으면 그대로', () {
    expect(tr('저장'), '저장');
    expect(tr('Bonjour'), 'Bonjour');
    expect(trf('{0}편 남음', [3]), '3편 남음');
  });
  test('고를 수 있는 화면 언어 — 한국어 + 20개, 가르치는 말(fr)은 없고 vi 가 있다', () {
    final codes = UiLang.langs.map((l) => l.$1).toList();
    expect(codes.length, 21);
    expect(codes.toSet().length, 21);
    expect(codes.contains('fr'), false);
    expect(codes.contains('vi'), true);
    expect(codes.first, 'ko');
  });
}
