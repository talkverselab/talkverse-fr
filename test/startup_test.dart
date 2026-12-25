import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/embed.dart';
import 'package:french_universe/screens/ui_lang_select_screen.dart';
import 'package:french_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 서버가 끝내 답하지 않는 망 — 요청이 영영 끝나지 않는다.
class _DeadNet extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _DeadClient();
}

class _DeadClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) => Completer<HttpClientRequest>().future;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => Completer<HttpClientRequest>().future;
  @override
  void close({bool force = false}) {}
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 켤 때 서버 답·낱말 저장을 기다리지 않고 첫 화면을 바로 그린다(uk 12-25 「로고만 오래 보임」).
/// 통합 앱이 부르는 꼴(embedInit() = embedded) 그대로 시험한다.
void main() {
  testWidgets('통합 앱: 서버가 답하지 않아도 embedInit 이 바로 끝나 시작 화면이 뜨고, 시간이 지나면 다음 화면으로 넘어간다', (t) async {
    final dir = Directory.systemTemp.createTempSync('startup');
    addTearDown(() => dir.deleteSync(recursive: true));
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
    final savedNet = HttpOverrides.current;
    HttpOverrides.global = _DeadNet();
    addTearDown(() => HttpOverrides.global = savedNet);

    await t.runAsync(() async {
      final sw = Stopwatch()..start();
      await embedInit();
      expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
      expect(embedded, isTrue);

      await t.pumpWidget(embedApp(onSwitchLanguage: () {}));
      expect(find.byType(BootScreen), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
      expect(t.takeException(), isNull);

      // 원고 3초·그림 목록 10초 상한이 지나면 오프라인으로 열린다
      while (sw.elapsed < const Duration(seconds: 20) && find.byType(BootScreen).evaluate().isNotEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await t.pump();
      }
      expect(find.byType(BootScreen), findsNothing);
      expect(find.byType(UiLangSelectScreen), findsOneWidget); // 첫 실행이라 언어 고르기
    });
    expect(ScriptSync.startupWait, const Duration(seconds: 3));
  });
}
