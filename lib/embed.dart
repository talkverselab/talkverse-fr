import 'dart:async';

import 'package:flutter/material.dart';

import 'core/platform.dart';
import 'core/embed_env.dart';
import 'core/l10n.dart';
import 'core/prefs.dart';
import 'core/theme.dart';
import 'data/account.dart';
import 'data/db/app_database.dart';
import 'data/db/seed_loader.dart';
import 'data/purchase.dart';
import 'screens/l0_course_screen.dart' show L0Data;
import 'screens/main_screen.dart';
import 'screens/ui_lang_select_screen.dart';
import 'screens/sense_course_screen.dart' show SenseCourse;
import 'screens/sync_screen.dart';
import 'services/achievement_service.dart';
import 'services/content_sync.dart';
import 'services/curriculum_plan.dart';
import 'services/ko_reading.dart';
import 'services/learner_prefs.dart';
import 'services/script_sync.dart';
import 'services/usage.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 `~/talkverse/talkverse-app/EMBED_GUIDE.md`.
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp())`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
bool _inited = false;
bool _syncFirst = false;

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화 전부(화면 방향·runApp 제외). 여러 번 불러도 한 번만 한다.
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  if (standalone) await Prefs.migrate(); // 단독 앱 옛 설정 키 → fr_ 접두(한 번)
  appDb = AppDatabase();
  // 준비 단계는 하나가 실패해도 다음으로 — 시작 화면에서 멈추지 않게(외부 리뷰 12-13)
  Future<void> safe(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      debugPrint('embedInit: $e');
    }
  }
  await safe(() => SeedLoader(appDb).seedIfNeeded());
  await safe(KoReadingPrefs.load);
  await safe(LearnerPrefs.load); // 학습자 이름·성별 — 회화의 {name}·학습자 목소리
  await safe(AchievementService.instance.load); // 편 완주·그림 카드 기록(성과 데스크)
  Account.load(); // Talkverse ID — 저장된 로그인 표시 + 뒤에서 토큰 갱신(기다리지 않음). 로그인은 선택
  Usage.init().ignore(); // 화면 열람 기록(환불 규정의 열람률) — 실패해도 앱에는 영향 없음
  Purchase.ownStream = standalone; // 통합 앱이면 공용 결제가 구매 스트림을 넘겨준다
  // 상품 = PAYWALL_SPEC §1. 가격은 스토어 값만 보인다(코드에 원화를 두지 않음).
  await Purchase.configure('fr', const [
    Plan('lang_fr_1m', 1),
    Plan('lang_fr_3m', 3),
    Plan('lang_fr_1y', 12),
    Plan('lang_fr_life', 0),
    Plan('all_1y', 12, bundle: true),
    Plan('all_life', 0, bundle: true),
  ]);
  // 커리큘럼 단계·무료 경계(서버 DB) — 잠금 판단에 쓰므로 먼저 읽고, 서버 새 판은 뒤에서
  await safe(CurriculumPlanStore.instance.load);
  unawaited(CurriculumPlanStore.instance.refresh());
  // 회화 원고: 켤 때마다 무조건 서버 판 확인(그림·음성 내려받기와 따로, 일본어앱 빌드 114). 15초 넘으면 뒤에서 마저 받는다.
  // 새 판이 들어오면(15초 뒤 뒤에서 끝나도) 읽어 둔 언어감각·L0 문장을 버려 다시 읽게 한다. 회화는 DialogueService 가 스스로 다시 읽는다.
  final script = ScriptSync.instance.refresh().then((changed) {
    if (changed) {
      SenseCourse.clear();
      L0Data.clear();
    }
    return changed;
  });
  try {
    await script.timeout(ScriptSync.startupWait);
  } catch (_) {}
  await safe(UiLang.init); // 화면 언어(설명 언어) — 번역 묶음은 서버 원고로도 받는다
  await KoReadingPrefs.load(); // 화면 언어가 한국어가 아니면 독음 숨김
  // 그림(장면 컷·단어 그림) 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(2026-11-04)
  final v = WidgetsBinding.instance.platformDispatcher.views.first;
  final wide = v.physicalSize.shortestSide / v.devicePixelRatio >= 600;
  try {
    _syncFirst = await ContentSync.instance.init(large: wide).timeout(const Duration(seconds: 10)); // 그림 목록도 10초까지만
  } catch (_) {
    _syncFirst = false;
  }
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 설정 맨 위에 「다른 언어 배우기」.
/// [onOrientation] = 단독 앱이 화면 방향을 다시 계산할 때(통합 앱은 넘기지 않는다).
Widget embedApp({VoidCallback? onSwitchLanguage, void Function(double shortest)? onOrientation}) {
  switchLanguage = onSwitchLanguage;
  return FrenchUniverseApp(syncFirst: _syncFirst, onOrientation: onOrientation);
}

class FrenchUniverseApp extends StatelessWidget {
  final bool syncFirst;
  final void Function(double shortest)? onOrientation;
  const FrenchUniverseApp({super.key, this.syncFirst = false, this.onOrientation});

  @override
  Widget build(BuildContext context) {
    // 표시 언어가 바뀌면 key 가 바뀌어 앱 전체가 새로 그려진다 (홈으로 돌아감).
    return ValueListenableBuilder<int>(
      valueListenable: UiLang.notifier,
      builder: (context, lang, _) => MaterialApp(
        key: ValueKey('app-$lang'),
        title: tr('프랑스어유니버스'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.light,
        // 아이폰 Dynamic Type·갤럭시 글자 크기 설정이 커도 타일이 깨지지 않게 1.2배까지만
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          if (onOrientation != null) WidgetsBinding.instance.addPostFrameCallback((_) => onOrientation!(mq.size.shortestSide));
          return MediaQuery(
            data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2)),
            // 아랍어·페르시아어 화면은 오른쪽에서 왼쪽으로(12-13) — 대화상자·메뉴도 이 아래라 함께 바뀐다
            child: Directionality(
              textDirection: UiLang.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Builder(builder: (c) => avoidDisplayFeatures(c, child ?? const SizedBox.shrink())), // 듀오 좌우 시스템 여백·경첩 비키기(core/platform.dart, 외부 리뷰 12-13)
            ),
          );
        },
        // 처음 켜면 화면 언어부터 고른다(43개국 출시, 2026-12-03)
        home: syncFirst && !SyncScreen.passed ? const SyncScreen(next: _Start()) : const _Start(),
      ),
    );
  }
}

/// 화면 언어를 아직 안 골랐으면 고르는 화면, 골랐으면 홈.
class _Start extends StatelessWidget {
  const _Start();

  @override
  Widget build(BuildContext context) {
    if (UiLang.chosen) return const MainScreen();
    return UiLangSelectScreen(
      onDone: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const MainScreen())),
    );
  }
}
