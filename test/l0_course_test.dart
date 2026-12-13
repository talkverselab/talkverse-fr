import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:french_universe/screens/l0_course_screen.dart';
import 'package:french_universe/services/content_sync.dart';
import 'package:french_universe/services/dialogue_audio.dart';
import 'package:french_universe/services/script_sync.dart';

/// L0 자주 쓰는 문장 — 자료 모양·하루 묶음·누적 복습 기록(2026-12-02).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final all = L0Data.parse(File('assets/data/sentences/fr_l0_sentences.json').readAsStringSync());

  test('문장마다 id·프랑스어·독음·뜻이 있고 id 가 겹치지 않는다', () {
    expect(all.length, greaterThanOrEqualTo(200));
    expect(all.map((x) => x.id).toSet().length, all.length);
    expect(all.where((x) => x.fr.isEmpty || x.rd.isEmpty || x.ko.isEmpty), isEmpty);
  });

  test('묶음 표가 없으면 하루 20문장 — 2일차 누적 복습은 앞 20문장', () {
    L0Data.bundles = const [];
    expect(L0Data.newOf(all, 1).length, 20);
    expect(L0Data.reviewOf(all, 1), isEmpty);
    expect(L0Data.reviewOf(all, 2).map((x) => x.id), L0Data.newOf(all, 1).map((x) => x.id));
    expect(L0Data.dayCount(all), (all.length / 20).ceil());
    expect(L0Data.rate({all[0].id}, all.take(4).toList()), 25);
  });

  test('상황 묶음(L0 지도, 12-13) — 문장 전부를 차례대로 한 번씩, 장소는 지도 장소 10곳, 묶음은 12문장 안팎', () {
    L0Data.bundles = L0Data.parseBundles(File('assets/data/sentences/fr_l0_bundles.json').readAsStringSync());
    addTearDown(() => L0Data.bundles = const []);
    final b = L0Data.bundles;
    expect([for (final x in b) ...x.ids], all.map((x) => x.id).toList());
    final places = (jsonDecode(File('assets/data/map_places.json').readAsStringSync())['places'] as List).map((p) => p['id']).toSet();
    expect(b.map((x) => x.place).toSet(), places);
    expect(b.every((x) => x.ids.length >= 8 && x.ids.length <= 15), isTrue);
    expect(L0Data.dayCount(all), b.length);
    expect(L0Data.reviewOf(all, 2).map((x) => x.id), b.first.ids);
  });

  test('지도 이름표·묶음 제목이 모든 화면 언어 번역 묶음에 있다(uk 12-13)', () {
    final names = [
      for (final p in (jsonDecode(File('assets/data/map_places.json').readAsStringSync())['places'] as List)) p['name'] as String,
      for (final b in (jsonDecode(File('assets/data/sentences/fr_l0_bundles.json').readAsStringSync())['sets'] as List)) b['title'] as String,
    ];
    for (final f in Directory('assets/data/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final s = (jsonDecode(f.readAsStringSync())['s'] as Map).cast<String, dynamic>();
      expect(names.where((n) => (s[n] ?? '').toString().isEmpty), isEmpty, reason: f.path);
    }
  });

  test('옛 하루 기록 → 묶음 기록(1일차를 봤으면 1~20번 문장만 든 묶음)', () async {
    L0Data.bundles = L0Data.parseBundles(File('assets/data/sentences/fr_l0_bundles.json').readAsStringSync());
    addTearDown(() => L0Data.bundles = const []);
    SharedPreferences.setMockInitialValues({'fr_l0_days_v1': ['1'], 'l0_days_v1': ['1']});
    expect(await L0Progress.days(), {'1'});
  });

  test('칭찬 — 처음·연속·고지', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await L0Cheer.record(10, now: DateTime(2026, 12, 2));
    expect(a.length, 2);
    final b = await L0Cheer.record(10, now: DateTime(2026, 12, 3));
    expect(b.single, contains('2'));
  });

  test('녹음 찾기 — 편 id 가 l0_ 로 시작하는 줄을 문장 글자로, 없으면 null(TTS)', () {
    final saved = ContentSync.instance.audioIndex;
    addTearDown(() => ContentSync.instance.audioIndex = saved);
    ContentSync.instance.audioIndex = {
      'l0_day1': {3: {'f': const AudioLine('audio/fr/l0_day1/3_f.mp4', 900, 'Ça va ?')}},
      'r0_x': {1: {'m': const AudioLine('k', 900, 'Merci.')}},
    };
    expect(DialogueAudio.instance.sentenceLine('ça va?')?.key, 'audio/fr/l0_day1/3_f.mp4');
    expect(DialogueAudio.instance.sentenceLine('Merci.'), isNull, reason: '회화 녹음은 쓰지 않는다');
  });

  testWidgets('복습 화면 — 뒤집고 아는 문장을 누르면 달성률과 칭찬', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(MaterialApp(home: L0ReviewScreen(items: all.take(2).toList())));
    expect(find.text(all[0].ko), findsOneWidget);
    expect(find.text(all[0].fr), findsNothing);
    await t.tap(find.byKey(const ValueKey('l0-yes')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-no')));
    await t.pumpAndSettle();
    expect(find.text('50%'), findsOneWidget);
    expect(await L0Progress.known(), {all[0].id});
  });

  test('서버 원고 — 새 판이 오면 그 문장을, 읽어 둔 것은 clear 뒤에 다시 읽는다', () async {
    const rel = 'sentences/fr_l0_sentences.json';
    final dir = Directory.systemTemp.createTempSync('l0_script');
    final saved = ScriptSync.instance;
    addTearDown(() {
      ScriptSync.instance = saved;
      L0Data.clear();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final body = json.encode({
      'sentences': [
        {'id': 'l0_x1', 'fr': 'Bonjour.', 'rd': '봉주르.', 'ko': '안녕하세요.'},
      ],
    });
    final tag = sha1.convert(utf8.encode(body)).toString().substring(0, 12);
    ScriptSync.instance = ScriptSync.forTest(
      dir: dir,
      baseline: {
        'rev': 1,
        'files': {rel: 'old'},
      },
      fetch: (url) async => url.endsWith('/index.json')
          ? json.encode({
              'rev': 2,
              'files': {rel: tag},
            })
          : body,
    );
    L0Data.clear();
    expect((await L0Data.load()).length, all.length, reason: '서버 판을 받기 전에는 앱 안 문장');
    expect(await ScriptSync.instance.refresh(), isTrue);
    expect((await L0Data.load()).length, all.length, reason: '읽어 둔 것');
    L0Data.clear();
    expect((await L0Data.load()).single.id, 'l0_x1');
  });
}
