import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/services/achievements.dart';

void main() {
  test('연속 일수 — 오늘 안 했으면 어제까지, 하루 비면 끊긴다', () {
    final now = DateTime(2026, 12, 3, 10);
    expect(Achieve.streakOf({}, now), 0);
    expect(Achieve.streakOf({'2026-12-03'}, now), 1);
    expect(Achieve.streakOf({'2026-12-02', '2026-12-01'}, now), 2); // 오늘은 아직 — 어제까지 센다
    expect(Achieve.streakOf({'2026-12-03', '2026-12-02', '2026-11-30'}, now), 2); // 12-01 이 비어 끊김
    expect(Achieve.streakOf({'2026-12-01'}, now), 0); // 어제도 안 함
    expect(Achieve.streakOf({'2026-12-01', '2026-11-30'}, DateTime(2026, 12, 1)), 2); // 달이 바뀌어도 이어짐
  });
}
