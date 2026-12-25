import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/data/access.dart';
import 'package:french_universe/services/dialogue_service.dart';

/// 토크버스 필수 회화(uk 12-14) — 서버 원고의 series 만으로 올라오고 내려간다(편 id 를 코드에 박지 않음).
void main() {
  final files = Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.contains('/tv_')).toList();

  test('필수 10편 — series 가 있고, 14줄 안팎, 무료', () {
    expect(files.length, 10);
    for (final f in files) {
      final d = Dialogue.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
      expect(d.series, '토크버스 필수 회화', reason: f.path);
      expect(d.essential, isTrue);
      expect(d.turns.length, inInclusiveRange(10, 18));
      expect(Access.dialogueFree(d), isTrue);
    }
  });

  test('서버 원고에서 series 를 빼면 필수 줄에서 내려간다', () {
    final j = jsonDecode(files.first.readAsStringSync()) as Map<String, dynamic>..remove('series');
    expect(Dialogue.fromJson(j).essential, isFalse);
  });
}
