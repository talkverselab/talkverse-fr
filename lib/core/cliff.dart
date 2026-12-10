import 'l10n.dart' show tr;

/// 프랑스어 절벽 구간(사용자 확정 2026-12-10, fr 창 「단계 구간·이름·홈 코스 진행」): 원형 상위 2,500개 = 100%,
/// L0 = 누적 60% 직전 · L1 = L0 를 뺀 나머지의 55% · L2·L3·L4 = L0·L1 을 뺀 나머지의 60·70·80%(it·es·pt·ru 조건, tools/cliff_fr.py p2500).
/// 끝 순위: L0 39 · L1 198 · L2 718 · L3 932 · L4 1,238 — 학습 범위 1,238 낱말. 그 뒤 2,000위까지는 「학습범위 밖」으로 목록에만 보인다.
/// 내부 구간 키 R1~R6 = L0·L1·L2·L3·L4·범위 밖(옛 R1~R5 끝값 44·61·146·491 은 폐기 — 구간 키를 기록에 쓰는 곳은 없다).
const List<int> kWordCliffs = [39, 198, 718, 932, 1238];
const List<double> kWordCliffPct = [59.9, 81.9, 92.8, 94.6, 96.4]; // 원형 상위 2,500개 대비 누적 %
const int kWordCap = 2000;
const double kWordCapPct = 99.0;
int get kLearnEnd => kWordCliffs.last;

/// 화면 이름 — 구간 R1~R5 → L0~L4, R6 → 학습범위 밖(번역은 부르는 쪽에서).
const kCliffNames = ['L0', 'L1', 'L2', 'L3', 'L4', '학습범위 밖'];
String cliffLabel(String region) {
  final m = RegExp(r'^R([1-6])$').firstMatch(region);
  if (m == null) return region;
  final n = kCliffNames[int.parse(m.group(1)!) - 1];
  return n.startsWith('L') ? n : tr(n);
}

/// 언어감각 급 id L1~L10 → 화면 S1~S10(S = 세션, VI_STANDARD §2). 내부 id·열람 기록 id 는 `L<n>` 그대로.
String senseLabel(String id) {
  final m = RegExp(r'^L(\d+)$').firstMatch(id);
  return m == null ? id : 'S${m.group(1)}';
}

String regionOf(int rank) {
  for (var i = 0; i < kWordCliffs.length; i++) {
    if (rank <= kWordCliffs[i]) return 'R${i + 1}';
  }
  return 'R6';
}
