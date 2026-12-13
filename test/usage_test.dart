import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/cliff.dart';
import 'package:french_universe/services/usage.dart';

/// 열람 기록 화면 ID 규칙(USAGE_LOG.md) — tools/usage_catalog_fr.py 가 내보내는 목록과 같은 모양이어야 센다.
void main() {
  test('결제 화면 한 줄·환불 기준 문구', () {
    expect(Usage.storeRefundLine, '환불 심사 때 이용 기록이 스토어에 제공될 수 있습니다.');
    expect(Usage.refundLine(30), '환불은 구입한 스토어의 정책에 따릅니다.');
    expect(Usage.lang, 'fr');
  });

  test('화면 이름 — 절벽 구간 L0~L4 + 학습범위 밖(끝 39·198·718·932·1,238), 언어감각 S1~S10, 내부 키는 그대로', () {
    expect(['R1', 'R2', 'R3', 'R4', 'R5'].map(cliffLabel), ['L0', 'L1', 'L2', 'L3', 'L4']);
    expect([1, 39, 40, 198, 199, 718, 719, 932, 933, 1238].map((r) => cliffLabel(regionOf(r))), ['L0', 'L0', 'L1', 'L1', 'L2', 'L2', 'L3', 'L3', 'L4', 'L4']);
    expect(regionOf(1239), 'R6');
    expect(regionOf(2000), 'R6');
    expect(senseLabel('L10'), 'S10');
  });
}
