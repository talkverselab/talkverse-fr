import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/prefs.dart';
import 'package:french_universe/core/ui_lang.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 첫 실행의 내려받기 화면은 언어 고르기보다 먼저 나온다 — 기기 언어로 보여야 한다(2026-12-25).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('ui_lang_first');
  setUpAll(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path));
  tearDownAll(() => dir.deleteSync(recursive: true));

  // 내려받기·언어 고르기 화면 문구
  const lines = [
    '프랑스어유니버스', '그림을 내려받는 중', '그림 내려받기', '처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.', '지금 받기',
    'Wi-Fi 에서 받기를 권합니다. 모바일 데이터로 받으면 요금이 들 수 있습니다.', '나중에 — 그림은 볼 때마다 받기', '나중에 — 앱 먼저 열기(뒤에서 계속 받음)',
    '그림 {0}장 · 약 {1}MB', '그림 {0}장을 받지 못했습니다. 다음에 앱을 켤 때 다시 받습니다.', '언어를 골라 주세요',
  ];

  test('고른 값이 없으면 기기 언어로 짐작하고 고르기 화면은 그대로 나온다', () async {
    SharedPreferences.setMockInitialValues({});
    await UiLang.init();
    expect(UiLang.code, 'en'); // 시험 기기 = en_US
    expect(UiLang.chosen, isFalse);
    for (final s in lines) {
      expect(UiLang.tr(s), isNot(matches(RegExp('[가-힣]'))), reason: s);
    }
  });

  test('20개 언어 묶음 모두에 내려받기 화면 문구가 있다', () {
    for (final (code, _, _) in UiLang.langs.skip(1)) {
      final j = json.decode(File('assets/data/i18n/$code.json').readAsStringSync()) as Map<String, dynamic>;
      for (final s in lines) {
        expect((j['s'] as Map).containsKey(s), isTrue, reason: '$code: $s');
      }
    }
  });

  test('고른 값이 있으면 기기 언어와 상관없이 그것을 쓴다', () async {
    SharedPreferences.setMockInitialValues({});
    await (await Prefs.getInstance()).setString('ui_lang', 'ko');
    await UiLang.init();
    expect(UiLang.code, 'ko');
    expect(UiLang.chosen, isTrue);
  });

  test('기기 언어 짐작 — 한국어는 한국어, 없는 말은 영어', () {
    expect(UiLang.guess(const Locale('ko', 'KR')), 'ko');
    expect(UiLang.guess(const Locale('ja', 'JP')), 'ja');
    expect(UiLang.guess(const Locale('zh', 'TW')), 'zh-Hant');
    expect(UiLang.guess(const Locale('tl', 'PH')), 'fil');
    expect(UiLang.guess(const Locale('sv', 'SE')), 'en');
  });
}
