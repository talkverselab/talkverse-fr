import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../services/script_sync.dart';
import 'l10n_dict.dart';
import 'embed_env.dart' show storePrefix;
import 'prefs.dart';

/// 화면 언어(설명 언어) — 출시 43개국에서 쓰는 말 가운데 고른다(사용자 지시 2026-12-03).
/// 처음 로그인할 때 고르고 프로필에서 바꾼다. 원문은 한국어이고, 번역 묶음 `i18n/<코드>.json` 이
/// 「한국어 문장 → 그 언어 문장」 표다. 묶음은 서버 원고(ScriptSync)로도 받아 빌드 없이 고칠 수 있다.
/// 묶음에 없는 문장은 한국어 그대로 나온다.
class UiLang {
  UiLang._();

  /// (코드, 그 언어로 쓴 이름, 한국어 이름)
  static const langs = <(String, String, String)>[
    ('ko', '한국어', '한국어'),
    ('en', 'English', '영어'),
    ('vi', 'Tiếng Việt', '베트남어'),
    ('ja', '日本語', '일본어'),
    ('zh-Hant', '繁體中文', '중국어 번체'),
    ('th', 'ไทย', '태국어'),
    ('id', 'Bahasa Indonesia', '인도네시아어'),
    ('ms', 'Bahasa Melayu', '말레이어'),
    ('fil', 'Filipino', '필리핀어'),
    ('my', 'မြန်မာ', '미얀마어'),
    ('km', 'ខ្មែរ', '크메르어'),
    ('lo', 'ລາວ', '라오어'),
    ('hi', 'हिन्दी', '힌디어'),
    ('uz', 'Oʻzbekcha', '우즈베크어'),
    ('kk', 'Қазақша', '카자흐어'),
    ('mn', 'Монгол', '몽골어'),
    ('es', 'Español', '스페인어'),
    ('pt', 'Português', '포르투갈어'),
    ('de', 'Deutsch', '독일어'),
    ('it', 'Italiano', '이탈리아어'),
    ('nl', 'Nederlands', '네덜란드어'),
  ];

  static String code = 'ko';
  static bool chosen = false;

  /// 값이 오르면 앱 전체를 다시 그린다(embed.dart 가 듣는다).
  static final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  /// 뜻풀이 묶음을 새로 받아 읽으면 오른다 — 떠 있는 탭 화면(홈·학습)이 듣고 다시 그린다.
  static final ValueNotifier<int> contentRev = ValueNotifier<int>(0);

  static const _key = 'ui_lang';
  static const _oldKey = 'app_lang'; // 옛 네 언어 돌려 고르기(ko·en·ja·zh)
  static Map<String, String> _old = const {}; // 옛 앱 안 사전(en·ja) — 묶음에 없는 문장의 받침
  static Map<String, String> _s = const {};
  static Map<String, String> _c = const {}; // 화면 문구와 한국어가 겹치는 낱말 뜻(「나」= Me / I)
  static List<(RegExp, String)> _t = const [];
  static final Map<String, String> _memo = {};
  static final _hangul = RegExp('[가-힣]');

  static String nameOf(String c) => langs.firstWhere((l) => l.$1 == c, orElse: () => langs.first).$2;

  static Future<void> init() async {
    final p = await Prefs.getInstance();
    var c = p.getString(_key);
    if (c == null) {
      // 옛 설정을 쓰던 사람은 다시 묻지 않는다(중국어는 번체 묶음으로)
      final o = p.getString(_oldKey);
      if (o != null) c = o == 'zh' ? 'zh-Hant' : o;
    }
    chosen = c != null;
    // 아직 안 골랐으면 기기 언어로 짐작해 둔다 — 첫 실행의 내려받기 화면이 언어 고르기보다 먼저 나온다(12-25).
    // chosen 은 false 그대로라 고르기 화면은 나온다.
    final use = c ?? guess();
    if (langs.any((l) => l.$1 == use)) {
      code = use;
      await _load();
    }
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess([Locale? device]) {
    final l = device ?? PlatformDispatcher.instance.locale;
    if (l.languageCode == 'zh') return 'zh-Hant';
    if (l.languageCode == 'tl') return 'fil';
    return langs.any((x) => x.$1 == l.languageCode) ? l.languageCode : 'en';
  }

  /// [restart] = 앱을 처음부터 다시 그린다(프로필에서 바꿀 때). 첫 실행에서는 다음 화면으로 넘어가기만 한다.
  static Future<void> set(String c, {bool restart = true}) async {
    code = c;
    chosen = true;
    final p = await Prefs.getInstance();
    await p.setString(_key, c);
    await _load();
    if (restart) notifier.value++;
  }

  static Future<void> _load() => _load0();

  /// 서버 원고를 늦게 받은 뒤 번역 묶음을 다시 읽고 떠 있는 화면에 알린다.
  static Future<void> reload() async {
    await _load0(fetch: false);
    contentRev.value++;
  }

  static Future<void> _load0({bool fetch = true}) async {
    final lang = code;
    if (fetch) {
      // 언어를 바꿀 때만 먼저 비운다 — 같은 언어를 다시 읽는 동안 한국어가 비치지 않게
      _memo.clear();
      _s = const {};
      _c = const {};
      _t = const [];
    }
    _old = switch (code) { 'en' => kDictEn, 'ja' => kDictJa, _ => const {} };
    if (code == 'ko') return;
    final s = <String, String>{};
    final t = <(RegExp, String)>[];
    final c = <String, String>{};
    // 화면 문구 묶음(앱 안 + 서버 원고) → 학습 자료 뜻풀이 묶음(기기에 받아 둔 것, 고른 언어 것만)
    final texts = <String>[];
    try {
      texts.add(await ScriptSync.instance.load('i18n/$lang.json'));
    } catch (_) {}
    try {
      final f = await _contentFile(lang);
      if (f.existsSync()) texts.add(await f.readAsString());
    } catch (_) {}
    for (final text in texts) {
      try {
        final j = json.decode(text) as Map<String, dynamic>;
        (j['s'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) s[k] = v;
        });
        (j['c'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) c[k] = v;
        });
        for (final e in (j['t'] as List? ?? const [])) {
          final ko = e[0] as String, tr = e[1] as String;
          if (tr.isEmpty) continue;
          // 「{0}편 남음」 → ^(.+?)편 남음$
          final parts = ko.split(RegExp(r'\{\d+\}'));
          final order = RegExp(r'\{(\d+)\}').allMatches(ko).map((m) => m[1]!).toList();
          final re = RegExp('^${parts.map(RegExp.escape).join('(.+?)')}\$', dotAll: true);
          var out = tr;
          for (var i = 0; i < order.length; i++) {
            out = out.replaceAll('{${order[i]}}', '\u0001$i\u0002');
          }
          t.add((re, out));
        }
      } catch (_) {/* 묶음이 없으면 한국어 그대로 */}
    }
    if (lang != code) return; // 읽는 사이에 다른 언어를 골랐다
    _memo.clear();
    _s = s;
    _c = c;
    _t = t;
    if (fetch) _fetchContent(code).ignore();
  }

  /// 학습 자료 뜻풀이 묶음 — 언어마다 크므로(수만 문장) 고른 언어 것만, 서버 자리
  /// `script/<앱>/i18n_content/<코드>.json` 에서 받는다. 서버 파일이 바뀌면(ETag) 다시 받아 다음 화면부터 쓴다.
  static Future<File> _contentFile(String c) async =>
      File('${(await getApplicationSupportDirectory()).path}/${storePrefix}i18n_content_$c.json');

  static Future<void> _fetchContent(String c) async {
    try {
      final p = await Prefs.getInstance();
      final tagKey = 'i18n_content_etag_$c';
      final f = await _contentFile(c);
      final r = await http.get(
        Uri.parse('https://auth.talkverse.uk/art/script/fr/i18n_content/$c.json'),
        headers: {if (f.existsSync() && p.getString(tagKey) != null) 'If-None-Match': p.getString(tagKey)!},
      ).timeout(const Duration(seconds: 40));
      if (r.statusCode != 200) return;
      json.decode(utf8.decode(r.bodyBytes)); // 깨진 것은 쓰지 않는다
      await f.writeAsBytes(r.bodyBytes, flush: true);
      final tag = r.headers['etag'];
      if (tag != null) await p.setString(tagKey, tag);
      if (c == code) {
        await _load0(fetch: false);
        contentRev.value++;
      }
    } catch (_) {/* 없거나 끊기면 다음에 */}
  }

  /// 낱말 뜻(학습 자료)을 고른 화면 언어로 — 같은 한국어가 화면 문구에도 있으면 학습 자료 쪽 번역을 쓴다.
  /// [word] = 프랑스어 낱말. 한국어 뜻이 같은 낱말끼리(dire·parler = 말하다) 번역이 다르면 묶음에 「뜻@낱말」 열쇠가 있다(2026-12-26).
  static String trWord(String ko, [String? word]) => code == 'ko' ? ko : (_c['$ko@$word'] ?? _c[ko] ?? tr(ko));

  /// 시험용 — 낱말 번역 묶음을 바로 넣는다.
  @visibleForTesting
  static void setWordsForTest(String lang, Map<String, String> words, {Map<String, String>? phrases}) {
    code = lang;
    _c = words;
    if (phrases != null) _s = phrases;
    _memo.clear();
  }

  /// 한국어 문장을 고른 화면 언어로. 표에 없으면 그대로.
  static String tr(String ko) {
    if (code == 'ko' || ko.isEmpty || !_hangul.hasMatch(ko)) return ko;
    final hit = _s[ko] ?? _old[ko];
    if (hit != null) return hit;
    final m = _memo[ko];
    if (m != null) return m;
    var out = ko;
    final trimmed = ko.trim();
    final h2 = trimmed.length != ko.length ? (_s[trimmed] ?? _old[trimmed]) : null;
    if (h2 != null) {
      out = ko.replaceFirst(trimmed, h2);
    } else {
      for (final (re, tpl) in _t) {
        final mm = re.firstMatch(ko);
        if (mm == null) continue;
        out = tpl.replaceAllMapped(RegExp('\u0001(\\d+)\u0002'), (x) => tr(mm.group(int.parse(x[1]!) + 1) ?? ''));
        break;
      }
    }
    if (_memo.length > 4000) _memo.clear();
    return _memo[ko] = out;
  }
}
