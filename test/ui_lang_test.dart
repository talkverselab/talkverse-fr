import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/l10n.dart';

void main() {
  test('한국어일 때는 그대로, 한글이 없으면 그대로', () {
    expect(tr('저장'), '저장');
    expect(tr('Bonjour'), 'Bonjour');
    expect(trf('{0}편 남음', [3]), '3편 남음');
  });
  test('고를 수 있는 화면 언어 — 한국어 + 28개(12-13 8개 더함), 가르치는 말(fr)은 없고 vi 가 있다, 아랍어·페르시아어만 RTL', () {
    final codes = UiLang.langs.map((l) => l.$1).toList();
    expect(codes.length, 29);
    expect(codes.toSet().length, 29);
    expect(codes.sublist(21), ['zh-Hans', 'ru', 'tr', 'pl', 'hu', 'el', 'ar', 'fa']);
    expect(codes.where(UiLang.isRtl).toList(), ['ar', 'fa']);
    expect(UiLang.rtl, false);
    expect(UiLang.arrowFwd, '→');
    expect(codes.contains('fr'), false);
    expect(codes.contains('vi'), true);
    expect(codes.first, 'ko');
  });
}
