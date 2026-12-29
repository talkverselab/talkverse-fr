import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../data/db/app_database.dart' show TurnRow;
import 'content_sync.dart';
import 'dialogue_service.dart';
import 'learner_prefs.dart';
import 'tts_service.dart';

/// 회화 턴 녹음(mp4) — 일본어앱 `DialogueAudio` 를 옮김(2026-11-22, 사용자 지시 「음성이 없는 건 TTS 로」).
///
/// 목록은 `ContentSync.audioIndex`(편 → 턴 → 판 m·f, 학습자 성별의 판). 받아 둔 파일이 있으면 파일로, 없으면 주소로 재생한다.
/// 녹음이 없거나 대사를 고쳐 옛 녹음이 안 맞는 턴은 기기 TTS 로 읽는다. 새 녹음이 올라오면 그때부터 녹음이 먼저.
class DialogueAudio {
  DialogueAudio._();
  static final DialogueAudio instance = DialogueAudio._();

  AudioPlayer? _player;
  Completer<void>? _wait;
  int _gen = 0;

  /// 이 턴에 쓸 녹음(없거나 원고와 안 맞으면 null).
  AudioLine? line(String episodeId, int turn, {required String script}) {
    final l = ContentSync.instance.audioIndex[episodeId]?[turn]?[LearnerPrefs.isFemale ? 'f' : 'm'];
    if (l == null) return null;
    return audioFitsScript(l.text, script) ? l : null;
  }

  /// 녹음을 끝까지 재생한다. 녹음이 없거나 재생에 실패하면 false(부르는 쪽이 TTS 로 넘긴다).
  Future<bool> play(String episodeId, int turn, {double rate = 1.0, required String script}) =>
      playLine(line(episodeId, turn, script: script), rate: rate, tag: '$episodeId/$turn');

  /// L0 자주 쓰는 문장 — 서버 음성 목록에서 편 id 가 `l0_` 로 시작하는 줄을 **문장 글자**로 찾는다(uk 2026-12-02, 베트남어앱 방식).
  /// 학습자 성별 판이 먼저, 없으면 다른 판.
  AudioLine? sentenceLine(String text) {
    final want = LearnerPrefs.isFemale ? 'f' : 'm';
    AudioLine? other;
    for (final e in ContentSync.instance.audioIndex.entries) {
      if (!e.key.startsWith('l0_') && !e.key.startsWith('sense_')) continue; // L0 문장 · 언어감각 예문(2026-12-03)
      for (final voices in e.value.values) {
        for (final v in voices.entries) {
          if (!audioFitsScript(v.value.text, text)) continue;
          if (v.key == want) return v.value;
          other ??= v.value;
        }
      }
    }
    return other;
  }

  Future<bool> playLine(AudioLine? l, {double rate = 1.0, String tag = ''}) async {
    if (l == null) return false;
    final my = ++_gen;
    try {
      await TtsService.instance.stop();
      final p = _player ??= AudioPlayer();
      await p.stop();
      final old = _wait;
      if (old != null && !old.isCompleted) old.complete(); // 끝까지 들은 녹음은 이미 끝나 있다 — 또 끝내면 오류가 나 다음 줄부터 기기 음성으로 넘어갔다(12-29)
      final done = _wait = Completer<void>();
      final sub = p.onPlayerComplete.listen((_) {
        if (!done.isCompleted) done.complete();
      });
      try {
        final url = '${ContentSync.instance.base}/${l.key}';
        final f = ContentSync.instance.localFile(url);
        await p.setPlaybackRate(rate);
        await p.play(f != null ? DeviceFileSource(f.path) : UrlSource(url)).timeout(const Duration(seconds: 12));
        if (my != _gen) return true;
        await p.setPlaybackRate(rate); // 일부 기기는 재생을 시작한 뒤에야 속도가 먹는다
        await done.future.timeout(Duration(milliseconds: (l.ms / rate).round() + 6000), onTimeout: () {});
      } finally {
        await sub.cancel();
      }
      return true;
    } catch (e) {
      debugPrint('DialogueAudio: 재생 실패 $tag $e');
      return false;
    }
  }

  Future<void> stop() async {
    _gen++;
    final w = _wait;
    if (w != null && !w.isCompleted) w.complete();
    try {
      await _player?.stop();
    } catch (_) {}
    await TtsService.instance.stop();
  }
}

/// 턴 하나 읽기: 녹음이 있으면 그것, 없으면 기기 TTS(화자 성별 목소리). 끝날 때까지 기다린다.
Future<void> speakTurn(Dialogue d, DialogueTurn t, {double rate = 1.0}) async {
  if (await DialogueAudio.instance.play(d.id, t.num, rate: rate, script: t.tl)) return;
  final s = t.tl.replaceAll(RegExp(r'\([^)]*\)'), '').replaceAll(RegExp(r'\{[a-z_]+\}'), '').trim();
  await TtsService.instance.speakAs(s, gender: d.voiceGender(t.speaker), rate: rate * 0.45);
}

/// DB 의 회화 줄 하나 읽기(문장 카드·문장 말하기·청크 검색·학습 탭 회화): 녹음이 화면 글과 맞으면 녹음, 아니면 기기 TTS(12-29).
Future<void> speakRow(TurnRow t, {required String gender}) async {
  final id = t.episodeId;
  if (id != null && await DialogueAudio.instance.play(id, t.num, script: t.es)) return;
  await TtsService.instance.speakAs(t.es, gender: t.speaker == 'A' ? LearnerPrefs.gender.value : gender);
}

/// L0 문장·언어감각 예문 하나 읽기: 녹음이 있으면 그것, 없으면 기기 TTS.
Future<void> speakSentence(String text) async {
  if (await DialogueAudio.instance.playLine(DialogueAudio.instance.sentenceLine(text), tag: 'l0')) return;
  await TtsService.instance.speak(text);
}

/// 녹음 글이 원고 줄과 같은 말인가. 자리 표시({name} …)는 아무 글이나, 대소문자·문장부호·띄어쓰기는 보지 않는다
/// — 대사 자체를 다시 쓴 줄만 「안 맞음」.
bool audioFitsScript(String audio, String script) {
  String norm(String s) => s.toLowerCase().replaceAll(RegExp(r"[\s,.!?…:;«»“”'’\-–—()]"), '');
  final parts = script.split(RegExp(r'\{[a-z_]+\}')).map((p) => RegExp.escape(norm(p)));
  return RegExp('^${parts.join('.*?')}\$').hasMatch(norm(audio));
}
