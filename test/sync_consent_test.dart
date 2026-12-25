import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/embed_env.dart' as env;
import 'package:french_universe/screens/sync_screen.dart';
import 'package:french_universe/services/content_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱의 서버 주소를 이 시험의 로컬 서버로 돌린다.
class _ToLocal extends HttpOverrides {
  final int port;
  _ToLocal(this.port);
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(super.createHttpClient(context), port);
}

class _Client implements HttpClient {
  final HttpClient real;
  final int port;
  _Client(this.real, this.port);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => real.getUrl(Uri(scheme: 'http', host: '127.0.0.1', port: port, path: url.path, query: url.hasQuery ? url.query : null));
  @override
  void close({bool force = false}) => real.close(force: force);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 그림은 「지금 받기」를 누르기 전에는 받지 않고, 「나중에」는 정말 멈추며, 설정에서 이어 받는다(사용자 지시 2026-12-25). 통합 앱 방식(embedded)으로 돈다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('묻기 전에는 안 받음 → 나중에 = 멈춤·다시 안 물음 → 설정에서 받다 멈추고 이어 받기', (t) async {
    env.embedded = true;
    addTearDown(() => env.embedded = false);
    final dir = Directory.systemTemp.createTempSync('fr_consent');
    addTearDown(() => dir.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);

    const words = 40, sounds = 10, total = words + sounds;
    var images = 0;
    var audioDown = false;
    var gate = Completer<void>();
    final server = (await t.runAsync(() => HttpServer.bind('127.0.0.1', 0)))!;
    await t.runAsync(() async => server.listen((r) async {
      if (r.uri.path.endsWith('/scene/manifest')) {
        r.response.write('{"items":[]}');
      } else if (r.uri.path.endsWith('/audio/manifest')) {
        if (audioDown) r.response.statusCode = 500;
        r.response.write(json.encode({'items': [for (var i = 1; i <= sounds; i++) {'episode': 'e', 'turn': i, 'voice': 'f', 'key': 'audio/$i.mp4?v=a'}]}));
      } else if (r.uri.path.endsWith('/manifest')) {
        r.response.write(json.encode({'items': [for (var i = 0; i < words; i++) {'key_512': 'words/$i.jpg?v=a'}]}));
      } else {
        images++;
        await gate.future;
        r.response.write('x');
      }
      await r.response.close();
    }));
    addTearDown(() => t.runAsync(() => server.close(force: true)));
    final old = HttpOverrides.current;
    HttpOverrides.global = _ToLocal(server.port);
    addTearDown(() => HttpOverrides.global = old);
    Future<void> settle([int ms = 300]) async {
      await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    // 기계가 바빠도 흔들리지 않게 시간이 아니라 상태를 기다린다(20초까지)
    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 100 && !ok(); i++) {
        await settle(200);
      }
      await settle(100);
    }

    final sync = ContentSync.instance;
    expect(await t.runAsync(sync.init), isTrue); // 처음 = 물어야 한다
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Text('HOME'))));
    await settle();
    expect(find.text('그림 40장 · 음성 10개 · 약 1MB'), findsOneWidget);
    expect(images, 0, reason: '누르기 전에는 받지 않는다');

    await t.runAsync(() => t.tap(find.text('나중에')));
    await until(() => find.text('HOME').evaluate().isNotEmpty);
    expect(find.text('HOME'), findsOneWidget);
    expect(images, 0);
    expect(await t.runAsync(sync.init), isFalse, reason: '같은 판이면 다시 묻지 않는다');
    audioDown = true;
    expect(await t.runAsync(sync.init), isFalse, reason: '음성 목록만 이번에 못 받아도 다시 묻지 않는다');
    audioDown = false;

    // 설정에서 열어 받다가 그만두면 멈춘다
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(MaterialApp(key: UniqueKey(), navigatorKey: nav, home: const Text('SET')));
    unawaited(nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
    await until(() => find.text('지금 받기').evaluate().isNotEmpty);
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    await until(() => images >= 6 && find.text('멈추기').evaluate().isNotEmpty);
    expect(images, 6); // 한 번에 여섯 장
    // 멈춤 → 받기 → 멈춤을 이어 눌러도 멈춘 채로 있다
    await t.runAsync(() => t.tap(find.text('멈추기')));
    await until(() => find.text('지금 받기').evaluate().isNotEmpty);
    expect(find.text('지금 받기'), findsOneWidget);
    expect(images, 6);
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    await until(() => images >= 6 && find.text('멈추기').evaluate().isNotEmpty);
    await t.runAsync(() => t.tap(find.text('멈추기')));
    await until(() => find.text('지금 받기').evaluate().isNotEmpty);
    gate.complete();
    await until(() => sync.missing == total - 6);
    await settle(600);
    expect(images, 6, reason: '멈추면 더 받지 않는다');
    expect(sync.missing, total - 6);
    expect(find.textContaining('그림 34장 · 음성 10개'), findsOneWidget);

    // 멈추자마자 다시 누르면 멈추는 중인 앞의 받기에 붙지 않고 새로 받아 끝까지 간다
    gate = Completer<void>();
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    await until(() => images >= 6 && find.text('멈추기').evaluate().isNotEmpty);
    await t.runAsync(() => t.tap(find.text('멈추기')));
    await until(() => find.text('지금 받기').evaluate().isNotEmpty);
    await t.runAsync(() => t.tap(find.text('지금 받기')));
    await until(() => images >= 6 && find.text('멈추기').evaluate().isNotEmpty);
    gate.complete();
    await until(() => find.text('그림과 음성을 모두 받았습니다.').evaluate().isNotEmpty);
    expect(sync.missing, 0);
    expect(images, total);
    expect(find.text('그림과 음성을 모두 받았습니다.'), findsOneWidget);
    await t.tap(find.text('닫기'));
    await t.pumpAndSettle();
    expect(find.text('SET'), findsOneWidget);
    expect(find.byType(SyncScreen), findsNothing);
  });

  testWidgets('작은 화면(320×568)에서 묻는 화면이 넘치지 않는다', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final sync = ContentSync.instance;
    sync.debugWant({'words/new.jpg': 'b', 'audio/new.mp4': 'b'});
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Text('HOME'))));
    expect(find.text('나중에'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('새 문구는 화면 언어 20개에 모두 있다', () {
    final src = File('lib/screens/sync_screen.dart').readAsStringSync();
    const extra = ['그림 {0}장 · 음성 {1}개 · 약 {2}MB', '{0}개를 받지 못했습니다.', '탭해서 확인'];
    final keys = {...extra, for (final m in RegExp(r"tr\('([^']+)'\)").allMatches(src)) m[1]!};
    final files = Directory('assets/data/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
    expect(files.length, 20);
    for (final f in files) {
      final s = (json.decode(f.readAsStringSync()) as Map)['s'] as Map;
      expect([for (final k in keys) if (s[k] == null && k != '프랑스어유니버스') k], isEmpty, reason: f.path);
    }
  });
}
