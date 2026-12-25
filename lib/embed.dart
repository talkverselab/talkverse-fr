import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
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

/// 켤 때 뒤에서 하는 일의 결과 — null 이면 아직 하는 중(시작 화면), 끝나면 그림 내려받기 화면을 먼저 띄울지.
/// embedInit 이 도중에 실패해도 시작 화면에 갇히지 않게 처음 값은 false.
final ValueNotifier<bool?> _startup = ValueNotifier(false);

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
  await _safe(KoReadingPrefs.load);
  await _safe(LearnerPrefs.load); // 학습자 이름·성별 — 회화의 {name}·학습자 목소리
  await _safe(AchievementService.instance.load); // 편 완주·그림 카드 기록(성과 데스크)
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
  await _safe(CurriculumPlanStore.instance.load);
  unawaited(CurriculumPlanStore.instance.refresh());
  // 오래 걸리는 일은 기다리지 않는다 — 시작 화면을 먼저 그리고 뒤에서 한다(uk 12-25: 느린 망에서 로고만 오래 보임)
  _startup.value = null;
  _startupWork().then((v) => _startup.value = v, onError: (Object e) {
    debugPrint('embedInit: $e');
    _startup.value = false;
  });
}

/// 준비 단계는 하나가 실패해도 다음으로 — 시작 화면에서 멈추지 않게(외부 리뷰 12-13)
Future<void> _safe(Future<void> Function() f) async {
  try {
    await f();
  } catch (e) {
    debugPrint('embedInit: $e');
  }
}

/// 시작 화면이 떠 있는 동안 할 일 셋을 함께 한다. 돌려주는 값 = 그림 내려받기 화면을 먼저 띄울지.
Future<bool> _startupWork() async {
  // 회화 원고: 켤 때마다 무조건 서버 판 확인(그림·음성 내려받기와 따로, 일본어앱 빌드 114). [ScriptSync.startupWait] 넘으면 뒤에서 마저 받는다.
  // 새 판이 들어오면(늦게 끝나도) 읽어 둔 언어감각·L0 문장을 버려 다시 읽게 한다. 회화는 DialogueService 가 스스로 다시 읽는다.
  Future<void> script() async {
    var late = false;
    final got = ScriptSync.instance.refresh().then((changed) {
      if (!changed) return;
      SenseCourse.clear();
      L0Data.clear();
      if (late) UiLang.reload().ignore(); // 화면 언어 묶음은 이미 읽었으니 새 판으로 다시
    });
    try {
      await got.timeout(ScriptSync.startupWait);
    } catch (_) {
      late = true;
    }
    await _safe(UiLang.init); // 화면 언어(설명 언어) — 번역 묶음은 서버 원고로도 받는다
    await _safe(KoReadingPrefs.load); // 화면 언어가 한국어가 아니면 독음 숨김
  }

  // 그림(장면 컷·단어 그림) 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(2026-11-04). 그림 목록도 10초까지만
  Future<bool> art() async {
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    final wide = v.physicalSize.shortestSide / v.devicePixelRatio >= 600;
    try {
      return await ContentSync.instance.init(large: wide).timeout(const Duration(seconds: 10));
    } catch (_) {
      return false;
    }
  }

  final (_, _, syncFirst) = await (_safe(() => SeedLoader(appDb).seedIfNeeded()), script(), art()).wait;
  return syncFirst;
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 설정 맨 위에 「다른 언어 배우기」.
/// [onOrientation] = 단독 앱이 화면 방향을 다시 계산할 때(통합 앱은 넘기지 않는다).
Widget embedApp({VoidCallback? onSwitchLanguage, void Function(double shortest)? onOrientation}) {
  switchLanguage = onSwitchLanguage;
  return FrenchUniverseApp(startup: _startup, onOrientation: onOrientation);
}

class FrenchUniverseApp extends StatelessWidget {
  final ValueListenable<bool?> startup;
  final void Function(double shortest)? onOrientation;
  const FrenchUniverseApp({super.key, required this.startup, this.onOrientation});

  @override
  Widget build(BuildContext context) {
    // 표시 언어가 바뀌면 key 가 바뀌어 앱 전체가 새로 그려진다 (홈으로 돌아감).
    return ValueListenableBuilder<bool?>(
      valueListenable: startup,
      builder: (context, syncFirst, _) => syncFirst == null ? const BootScreen() : _app(syncFirst),
    );
  }

  Widget _app(bool syncFirst) {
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
            child: Builder(builder: (c) => avoidDisplayFeatures(c, child ?? const SizedBox.shrink())), // 듀오 좌우 시스템 여백·경첩 비키기(core/platform.dart, 외부 리뷰 12-13)
          );
        },
        // 처음 켜면 화면 언어부터 고른다(43개국 출시, 2026-12-03)
        home: syncFirst && !SyncScreen.passed ? const SyncScreen(next: _Start()) : const _Start(),
      ),
    );
  }
}

/// 켤 때 할 일을 하는 동안 바로 보이는 시작 화면. 화면 언어를 아직 모르므로 글자는 배우는 언어 이름만.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AppColors.washi,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Français', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.sumi, decoration: TextDecoration.none)),
              SizedBox(height: 24),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.beni)),
            ]),
          ),
        ),
      );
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
