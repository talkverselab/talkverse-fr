import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/services/art_service.dart';

/// 장면 그림은 대화를 컷 수로 고르게 나눠 보인다(2026-12-26).
void main() {
  List<int> cuts(int total, int n) => [for (var t = 1; t <= total; t++) ArtService.cutNo(t, total, n)];
  test('대사를 컷 수로 고르게 나눈다', () {
    expect(cuts(8, 4), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(cuts(10, 4), [1, 1, 1, 2, 2, 3, 3, 3, 4, 4]);
    expect(cuts(14, 4), [1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4]);
    expect(cuts(6, 3), [1, 1, 2, 2, 3, 3]);
    expect(cuts(5, 1), [1, 1, 1, 1, 1]);
  });
}
