import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import '../core/prefs.dart';
import '../core/embed_env.dart';

/// 그림(장면 컷·단어 그림) 기기 내려받기 + 버전 관리 — 사용자 지시 2026-11-04
/// "앱 시작할 때 로딩하면서 다운로드 받고, 업데이트 번호가 다르면 갱신".
///
/// - 시작 때 매니페스트 둘(단어 그림 `/art/fr/manifest`, 장면 컷 `/art/fr/scene/manifest`)을 받아
///   기기에 맞는 크기(폰 584·512, 태블릿 1168·512)의 파일 목록을 만들고, 그 목록의 `?v=` 해시로 **그림 버전**을 계산한다.
/// - 저장된 버전과 다르면(처음 설치 포함) 로딩 화면(`SyncScreen`)에서 바뀐 파일만 내려받는다(같은 `?v=` 는 건너뜀).
///   묻기 전에는 받지 않는다. 「나중에」·「그만 받기」는 정말 멈추고 같은 버전이면 켤 때 다시 묻지 않는다 — 프로필 설정에서 이어 받는다(사용자 12-25).
///   아직 없는 그림·음성은 네트워크로 바로 보이고 들린다.
/// - 파일은 앱 지원 폴더 `art/<키>` 에 두고, 색인 `art/index.json`(키 → v) 으로 관리한다.
/// - 그림을 그리는 쪽은 `artProvider(url)` 로 — 기기에 있으면 파일, 없으면 네트워크.
/// - 회화·단어 DB 버전은 번들 `assets/data/version.json` 의 `db` 번호(SeedLoader 가 비교).
class SyncProgress {
  final String phase; // idle | manifest | download | done | offline
  final int done, total;
  final bool running;
  const SyncProgress(this.phase, this.done, this.total, this.running);
  double get ratio => total == 0 ? 0 : done / total;
}

/// 회화 턴 녹음 한 줄(`/art/fr/audio/manifest` items[{episode,turn,voice(m·f),key,ms,text,…}]).
class AudioLine {
  final String key; // ?v 포함
  final int ms;
  final String text; // 녹음한 대사(원고와 맞는지 볼 때)
  const AudioLine(this.key, this.ms, this.text);
}

class ContentSync {
  ContentSync._();
  static final ContentSync instance = ContentSync._();

  static const wordsManifestUrl = 'https://auth.talkverse.uk/art/fr/manifest';
  static const sceneManifestUrl = 'https://auth.talkverse.uk/art/fr/scene/manifest';
  static const _prefVersion = 'art_version_v1';
  static const _prefLater = 'art_later_v1'; // 「나중에」를 고른 그림 버전
  static const _prefScene = 'art_scene_manifest_v1';
  /// 회화 녹음(2026-11-22, 일본어앱 꼴): 있으면 녹음, 없으면 기기 TTS. 목록이 비어도·실패해도 그림 받기는 그대로.
  static const audioManifestUrl = 'https://auth.talkverse.uk/art/fr/audio/manifest';
  static const _prefAudio = 'art_audio_manifest_v1';
  static const _concurrency = 6;

  final ValueNotifier<SyncProgress> progress = ValueNotifier(const SyncProgress('idle', 0, 0, false));
  Directory? _dir;
  final Map<String, String> _index = {}; // 키(?v 뺀 것) → v
  final Map<String, String> _wanted = {}; // 키 → v (이번 버전 목록)
  String _base = 'https://auth.talkverse.uk/art';
  String? _wantedVersion;
  bool _large = false;
  bool _cancel = false;
  Map<String, Map<int, String>> sceneIndex = {}; // 편id → {컷 → 키(?v 포함)} — ArtService 가 네트워크 전에 본다
  Map<String, Map<int, Map<String, AudioLine>>> audioIndex = {}; // 편id → {턴 → {m|f → 녹음}}
  String get base => _base;

  /// 시작 때 한 번. 색인을 읽고 매니페스트를 받아 "받을 게 있는지"를 돌려준다(오프라인이면 false).
  Future<bool> init({bool large = false}) => _initing ??= _init(large).whenComplete(() => _initing = null);
  Future<bool>? _initing;

  Future<bool> _init(bool large) async {
    _large = large;
    try {
      _dir = Directory('${await dataDir()}/art'); // 이 언어 폴더(통합 앱에서 다른 언어와 겹치지 않게)
      if (!await _dir!.exists()) await _dir!.create(recursive: true);
      final f = File('${_dir!.path}/index.json');
      if (await f.exists()) _index.addAll((json.decode(await f.readAsString()) as Map).cast<String, String>());
    } catch (e) {
      debugPrint('ContentSync: 색인 읽기 실패 $e');
    }
    final prefs = await Prefs.getInstance();
    // 저장된 장면 매니페스트가 있으면 먼저 색인으로(오프라인 대비)
    final cachedScene = prefs.getString(_prefScene);
    if (cachedScene != null) _applyScene(cachedScene);
    final cachedAudio = prefs.getString(_prefAudio);
    if (cachedAudio != null) _applyAudio(cachedAudio);
    progress.value = const SyncProgress('manifest', 0, 0, true);
    final ok = await _fetchManifests(prefs);
    if (!ok) {
      progress.value = const SyncProgress('offline', 0, 0, false);
      return false;
    }
    final missing = _wanted.entries.where((e) => _index[e.key] != e.value).length;
    final stored = prefs.getString(_prefVersion);
    final need = missing > 0 && stored != _wantedVersion;
    progress.value = SyncProgress(need ? 'download' : 'done', _wanted.length - missing, _wanted.length, false);
    if (!need && stored != _wantedVersion) await prefs.setString(_prefVersion, _wantedVersion!);
    return need && prefs.getString(_prefLater) != _wantedVersion;
  }

  /// 서버 목록을 받아 두었는가(없으면 몇 개인지 모른다).
  bool get listed => _wantedVersion != null;

  /// 아직 받지 않은 파일 수.
  int get missing => _wanted.entries.where((e) => _index[e.key] != e.value).length;

  /// 시험용 — 받을 목록에 더한다.
  @visibleForTesting
  void debugWant(Map<String, String> m) => _wanted.addAll(m);

  /// 켤 때 목록을 못 받았으면 다시 받는다(설정에서 열 때). 받았으면 true.
  Future<bool> ensureListed() async {
    if (!listed) await init(large: _large);
    return listed;
  }

  /// 「나중에」 — 받기를 멈추고, 이 버전은 켤 때 다시 묻지 않는다.
  Future<void> later() async {
    cancel();
    final v = _wantedVersion;
    if (v != null) await (await Prefs.getInstance()).setString(_prefLater, v);
  }

  Future<bool> _fetchManifests(Prefs prefs) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      // 셋을 함께 받는다(차례로 받으면 그만큼 시작이 늦다). 녹음 목록은 없거나 실패해도 그림 받기는 실패로 보지 않는다(녹음이 아직 없는 언어)
      final audio = _get(client, audioManifestUrl).then<String?>((v) => v, onError: (Object _) => null);
      final (w, s) = await (_get(client, wordsManifestUrl), _get(client, sceneManifestUrl)).wait;
      if (w == null || s == null) return false;
      _wanted.clear();
      final wj = json.decode(w) as Map<String, dynamic>;
      _base = (wj['base'] as String? ?? _base).replaceAll(RegExp(r'/$'), '');
      for (final it in (wj['items'] as List? ?? const [])) {
        final k = (it as Map)['key_512'] as String?;
        if (k != null) _put(k);
      }
      _applyScene(s);
      await prefs.setString(_prefScene, s);
      final a = await audio;
      if (a != null) {
        _applyAudio(a);
        await prefs.setString(_prefAudio, a);
      } else if (prefs.getString(_prefAudio) case final old?) {
        _applyAudio(old); // 이번만 못 받은 것 — 앞서 받은 목록으로 세야 버전이 달라져 다시 묻는 일이 없다
      }
      final keys = _wanted.entries.map((e) => '${e.key}@${e.value}').toList()..sort();
      _wantedVersion = sha1.convert(utf8.encode(keys.join('\n'))).toString().substring(0, 16);
      return true;
    } catch (e) {
      debugPrint('ContentSync: 매니페스트 실패 $e');
      return false;
    } finally {
      client.close(force: true);
    }
  }

  void _applyScene(String body) {
    try {
      final sj = json.decode(body) as Map<String, dynamic>;
      _base = (sj['base'] as String? ?? _base).replaceAll(RegExp(r'/$'), '');
      final idx = <String, Map<int, String>>{};
      for (final it in (sj['items'] as List? ?? const [])) {
        final m = it as Map<String, dynamic>;
        final k = (_large ? m['key_1168'] : m['key_584']) as String? ?? m['key_1168'] as String?;
        final ep = m['episode'] as String?;
        final cut = m['cut'];
        if (k == null || ep == null || cut is! int) continue;
        idx.putIfAbsent(ep, () => {})[cut] = k;
        _put(k);
      }
      sceneIndex = idx;
    } catch (e) {
      debugPrint('ContentSync: 장면 매니페스트 해석 실패 $e');
    }
  }

  void _applyAudio(String body) {
    try {
      final aj = json.decode(body) as Map<String, dynamic>;
      final idx = <String, Map<int, Map<String, AudioLine>>>{};
      for (final it in (aj['items'] as List? ?? const [])) {
        final m = it as Map<String, dynamic>;
        final ep = m['episode'] as String?, k = m['key'] as String?, turn = m['turn'], v = m['voice'] as String?;
        if (ep == null || k == null || turn is! int || v == null) continue;
        idx.putIfAbsent(ep, () => {}).putIfAbsent(turn, () => {})[v] =
            AudioLine(k, (m['ms'] as num?)?.toInt() ?? 0, m['text'] as String? ?? '');
        _put(k);
      }
      audioIndex = idx;
    } catch (e) {
      debugPrint('ContentSync: 음성 매니페스트 해석 실패 $e');
    }
  }

  void _put(String keyWithV) {
    final i = keyWithV.indexOf('?v=');
    final key = i < 0 ? keyWithV : keyWithV.substring(0, i);
    final v = i < 0 ? '0' : keyWithV.substring(i + 3);
    _wanted[key] = v;
  }

  /// 모자란 파일을 내려받는다(여러 번 불러도 한 번만 돈다). 끝나면 버전을 저장.
  Future<void>? _running;
  Future<void> download() async {
    final stops = _stops;
    while (_running != null && _cancel) {
      await _running; // 멈추는 중이면 다 멈춘 뒤 새로 받는다
      if (stops != _stops) return; // 기다리는 사이 또 멈췄으면 시작하지 않는다
    }
    await (_running ??= _download().whenComplete(() => _running = null));
  }

  Future<void> _download() async {
    _cancel = false;
    final todo = _wanted.entries.where((e) => _index[e.key] != e.value).toList();
    var done = _wanted.length - todo.length;
    progress.value = SyncProgress('download', done, _wanted.length, true);
    final q = List.of(todo);
    var since = 0;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10); // 파일마다 새로 연결하지 않는다
    Future<void> worker() async {
      while (q.isNotEmpty && !_cancel) {
        final e = q.removeAt(0);
        if (await _fetchFile(client, e.key, e.value)) {
          _index[e.key] = e.value;
          since++;
        }
        done++;
        progress.value = SyncProgress('download', done, _wanted.length, true);
        if (since >= 20) {
          since = 0;
          await _saveIndex();
        }
      }
    }
    await Future.wait([for (var i = 0; i < _concurrency; i++) worker()]);
    client.close(force: true);
    await _saveIndex();
    final left = _wanted.entries.where((e) => _index[e.key] != e.value).length;
    if (left == 0 && _wantedVersion != null) {
      (await Prefs.getInstance()).setString(_prefVersion, _wantedVersion!);
    }
    progress.value = SyncProgress(left == 0 ? 'done' : 'download', _wanted.length - left, _wanted.length, false);
  }

  int _stops = 0; // 멈춤을 누른 횟수
  void cancel() {
    _cancel = true;
    _stops++;
  }

  Future<bool> _fetchFile(HttpClient client, String key, String v) async {
    try {
      final f = File('${_dir!.path}/$key');
      await f.parent.create(recursive: true);
      final req = await client.getUrl(Uri.parse('$_base/$key${v == '0' ? '' : '?v=$v'}'));
      req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-fr/0.1');
      final res = await req.close().timeout(const Duration(seconds: 40));
      if (res.statusCode != 200) {
        res.drain<void>().ignore();
        return false;
      }
      final tmp = File('${f.path}.part');
      final sink = tmp.openWrite();
      await res.pipe(sink).timeout(const Duration(seconds: 60)); // 본문 받기도 시간 제한(외부 리뷰 12-13)
      await tmp.rename(f.path);
      return true;
    } catch (e) {
      debugPrint('ContentSync: 받기 실패 $key $e');
      return false;
    }
  }

  Future<void> _saveIndex() async {
    try {
      await File('${_dir!.path}/index.json').writeAsString(json.encode(_index), flush: true);
    } catch (_) {}
  }

  /// 그림 주소(또는 키) → 기기 파일이 있으면 FileImage, 없으면 NetworkImage.
  ImageProvider provider(String url) {
    final f = localFile(url);
    return f != null ? FileImage(f) : NetworkImage(url);
  }

  File? localFile(String url) {
    if (_dir == null) return null;
    var key = url;
    if (key.startsWith(_base)) key = key.substring(_base.length);
    final i = key.indexOf('?v=');
    final v = i < 0 ? '0' : key.substring(i + 3);
    if (i >= 0) key = key.substring(0, i);
    key = key.replaceFirst(RegExp(r'^/'), '');
    if (_index[key] != v) return null;
    final f = File('${_dir!.path}/$key');
    return f.existsSync() ? f : null;
  }

  Future<String?> _get(HttpClient client, String url) async {
    final req = await client.getUrl(Uri.parse(url));
    req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-fr/0.1');
    final res = await req.close().timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      res.drain<void>().ignore();
      return null;
    }
    return await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 20));
  }

  /// 앞으로 받을 (그림 수, 음성 수, 대략 크기 MB). 장당 크기는 서버 파일 표본 150개씩 잰 평균(12-25):
  /// 단어 그림 18KB · 장면 컷 폰 45KB, 태블릿 248KB · 음성 24KB.
  (int, int, int) get estimate {
    var words = 0, cuts = 0, sounds = 0;
    for (final e in _wanted.entries) {
      if (_index[e.key] == e.value) continue;
      if (e.key.startsWith('audio/')) {
        sounds++;
      } else if (e.key.startsWith('scene/')) {
        cuts++;
      } else {
        words++;
      }
    }
    final kb = words * 18 + cuts * (_large ? 248 : 45) + sounds * 24;
    return (words + cuts, sounds, kb == 0 ? 0 : (kb / 1024).ceil());
  }
}

/// 그림 주소 → 기기 파일 우선 ImageProvider(모든 Image.network 자리에서 쓴다).
ImageProvider artProvider(String url) => ContentSync.instance.provider(url);
