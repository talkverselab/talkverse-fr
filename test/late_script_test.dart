import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/screens/dialogue_screen.dart';
import 'package:french_universe/services/dialogue_service.dart';
import 'package:french_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 서버 원고가 목록을 연 뒤에 늦게 와도 열려 있는 목록이 새 원고로 바뀐다(uk 12-25 ⑤).
void main() {
  testWidgets('늦게 온 원고가 열려 있는 편 목록에 보인다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('late_script');
    final saved = ScriptSync.instance;
    addTearDown(() {
      ScriptSync.instance = saved;
      dir.deleteSync(recursive: true);
    });
    const rel = 'dialogues/R1/life/zz_late.json';
    final src = json.decode(File('assets/data/dialogues/R1/life/tv_01.json').readAsStringSync()) as Map<String, dynamic>
      ..remove('series')
      ..['id'] = 'zz_late'
      ..['title'] = 'LATE-EPISODE';
    final text = json.encode(src);
    late final Completer<String?> index; // runAsync 안에서 만든다 — 밖에서 만들면 시험용 가짜 시계에 묶여 끝나지 않는다
    ScriptSync.instance = ScriptSync.forTest(
      dir: dir,
      fetch: (u) async => u.endsWith('/index.json') ? index.future : text,
      baseline: {'rev': 1, 'files': <String, String>{}},
    );
    await t.runAsync(() async {
      index = Completer<String?>();
      final svc = DialogueService.instance;
      await svc.ensureLoaded();
      final before = svc.list(region: 'R1', island: 'life').where((d) => !d.essential).length;
      await t.pumpWidget(const MaterialApp(home: DialogueListScreen(region: 'R1', island: 'life')));
      expect(t.widget<ListView>(find.byType(ListView)).semanticChildCount, before);

      index.complete(json.encode({'rev': 2, 'files': {rel: sha1.convert(utf8.encode(text)).toString().substring(0, 12)}}));
      final sw = Stopwatch()..start();
      while (svc.revision.value == 0 && sw.elapsed < const Duration(seconds: 20)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await t.pump();
      expect(svc.byId('zz_late'), isNotNull);
      expect(t.widget<ListView>(find.byType(ListView)).semanticChildCount, before + 1);
    });
  });
}
