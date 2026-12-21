import 'package:flutter/foundation.dart';

import '../services/curriculum_plan.dart';
import '../services/dialogue_service.dart';
import 'account.dart';
import 'entitlement.dart';
import 'purchase.dart';

/// 무료/유료 경계 — PAYWALL_SPEC.md(uk 정함, 사용자 「1 2 모두 진행」 2026-11-23).
/// 무료 = 커리큘럼 무료 단계(기본 1단계)·그 단계 회화 편(서버 목록이 없으면 R0·R1)·문법 앞 [freeSteps] 스텝·언어감각 앞 [freeSenseLevels] 급.
/// 유료 = 그 밖. 잠긴 곳은 숨기지 않고 자물쇠 → 결제 화면. 경계 값은 서버 커리큘럼 JSON(`free`·`freeSteps`·`freeSenseLevels`).
class Access {
  Access._();

  /// 이용권이 바뀌면(구매·복원·로그인) 다시 그린다.
  static final Listenable changes = Listenable.merge([Purchase.owned, Account.user]);

  @visibleForTesting
  static bool? premiumOverride;
  static bool get premium => premiumOverride ?? Entitlement.premium;

  static CurriculumPlan? get _plan => CurriculumPlanStore.instance.plan;
  static int get freeSteps => _plan?.freeSteps ?? 2;
  static int get freeSenseLevels => _plan?.freeSenseLevels ?? 5;

  /// 커리큘럼 단계 [n] 이 잠겼나.
  static bool stageLocked(int n) {
    if (premium) return false;
    final st = _plan?.stages.where((s) => s.n == n).firstOrNull;
    return !(st?.free ?? n == 1);
  }

  /// 회화 편이 무료인가 — 무료 단계 목록에 있으면. 서버 목록이 없으면 R0·R1.
  static bool dialogueFree(Dialogue d) {
    if (d.essential) return true; // 토크버스 필수 회화는 모두에게(uk 12-14)
    final m = _newId.firstMatch(d.id);
    if (m != null) return newDialogueFree(m.group(1)!, m.group(2)!, int.parse(m.group(3)!));
    final p = _plan;
    if (p == null) return d.region == 'R0' || d.region == 'R1';
    return p.stages.any((s) => s.free && s.dialogueIds.contains(d.id));
  }

  /// 새 회화(id `l<단계>_<주제>_<번호>`)의 무료 범위 — 사용자 2026-12-03: L1 절반 · L2~L4 다섯 편씩.
  /// L1 = 주제마다 1·2번 + 네 주제의 3번(20편), L2·L3 = 다섯 주제의 1번.
  static final _newId = RegExp(r'^l([1-4])_([a-z]+)_(\d+)$');
  static const _five = {'meet', 'friends', 'love', 'life', 'travel'};
  static bool newDialogueFree(String level, String topic, int n) {
    if (level == '1') return n <= 2 || (n == 3 && const {'meet', 'friends', 'love', 'life'}.contains(topic));
    return n == 1 && _five.contains(topic);
  }

  static bool dialogueLocked(Dialogue d) => !premium && !dialogueFree(d);

  /// 회화 레벨(R0~R5) 전체가 잠겼나(목록 머리에 자물쇠).
  static bool regionLocked(String region) =>
      !premium && DialogueService.instance.list(region: region).every((d) => !dialogueFree(d));

  /// 문법 스텝 — 보이는 순서의 [index](0부터).
  static bool grammarStepLocked(int index) => !premium && index >= freeSteps;

  /// 언어감각 급 — 보이는 순서의 [index](0부터).
  static bool senseLevelLocked(int index) => !premium && index >= freeSenseLevels;
}
