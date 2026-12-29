import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/data/db/app_database.dart';
import 'package:french_universe/services/content_sync.dart';
import 'package:french_universe/services/dialogue_audio.dart';

/// 녹음 하나가 끝난 뒤 다음 줄도 녹음으로 난다 — 전에는 두 번째부터 기기 음성으로 넘어갔다(12-29).
void main() {
  testWidgets('녹음을 이어서 틀어도 모두 녹음으로 난다', (t) async {
    final m = t.binding.defaultBinaryMessenger;
    const codec = StandardMethodCodec();
    final played = <String>[], spoken = <String>[];
    Future<void> emit(String id, Map<String, Object?> e) =>
        m.handlePlatformMessage('xyz.luan/audioplayers/events/$id', codec.encodeSuccessEnvelope(e), (_) {});
    m.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async {
      if (c.method == 'speak') spoken.add(c.arguments is Map ? '${(c.arguments as Map)['text']}' : '${c.arguments}');
      return c.method == 'getVoices' ? <Object>[] : 1;
    });
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global'), (_) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global/events'), (_) async => null);
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (c) async {
      final id = (c.arguments as Map)['playerId'] as String;
      if (c.method == 'create') {
        m.setMockMethodCallHandler(MethodChannel('xyz.luan/audioplayers/events/$id'), (_) async => null);
      }
      if (c.method == 'setSourceUrl') {
        played.add((c.arguments as Map)['url'] as String);
        Future<void>.delayed(const Duration(milliseconds: 1), () => emit(id, {'event': 'audio.onPrepared', 'value': true}));
      }
      if (c.method == 'resume') {
        Future<void>.delayed(const Duration(milliseconds: 20), () => emit(id, {'event': 'audio.onComplete'}));
      }
      return c.method == 'getCurrentPosition' || c.method == 'getDuration' ? 0 : null;
    });

    await t.runAsync(() async {
      final a = DialogueAudio.instance;
      for (var i = 1; i <= 3; i++) {
        expect(await a.playLine(AudioLine('audio/$i.mp4', 100, 'x')), isTrue, reason: '$i번째');
      }
      expect(played.map((u) => u.split('/').last), ['1.mp4', '2.mp4', '3.mp4']);

      // 문장 화면의 듣기 — 녹음 글이 화면 글과 같으면 녹음, 다르면 기기 음성
      played.clear();
      ContentSync.instance.audioIndex = {
        'e1': {1: {'m': const AudioLine('audio/row.mp4', 100, 'Salut !')}}
      };
      addTearDown(() => ContentSync.instance.audioIndex = {});
      TurnRow row(String es) => TurnRow(id: 1, level: 'L1', variety: 'fr_FR', episodeId: 'e1', num: 1, speaker: 'A', es: es);
      await speakRow(row('Salut !'), gender: 'female');
      expect(played.single, endsWith('row.mp4'));
      expect(spoken, isEmpty);
      await speakRow(row('Bonjour !'), gender: 'female');
      expect(played, hasLength(1));
      expect(spoken, ['Bonjour !']);
    });
  });
}
