/// 프랑스어 절벽 값 — 코드 한 곳(docs/CLIFF_FR.md, 2026-11-03 실측). 누적 55/60/70/80% 에 처음 닿는 순위가 R1~R4 의 끝, 그 밖은 R5.
/// R5 는 2,000위에서 끊는다(사용자 지시 2026-11-07). 2,000위 누적 = 2,500위 89.7% 에서 2,001~2,500위 몫(약 0.9%)을 뺀 값.
const List<int> kWordCliffs = [44, 61, 146, 491];
const int kWordCap = 2000;
const double kWordCapPct = 88.8;

/// 화면 이름(2026-12-01 사용자, VI_STANDARD §1): 절벽 구간 R1~R5 → L0·L1·L2·L3(R1·R2 는 둘 다 L0). 내부 키는 R1~R5 그대로.
const kCliffNames = ['L0', 'L0', 'L1', 'L2', 'L3']; // L0A·L0B 는 L0 하나로(사용자 2026-12-03). 내부 구간 R1·R2 와 기록 키는 그대로 — 옛 기록이 L0 로 합쳐 보인다
String cliffLabel(String region) {
  final m = RegExp(r'^R([1-5])$').firstMatch(region);
  return m == null ? region : kCliffNames[int.parse(m.group(1)!) - 1];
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
  return 'R5';
}
