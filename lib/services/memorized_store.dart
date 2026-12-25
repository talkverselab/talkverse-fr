import 'package:flutter/foundation.dart';
import '../core/prefs.dart';
import 'word_service.dart' show currentWord;

/// 외우기 모드: 전체 보기 / 프랑스어·독음 가림 / 뜻 가림.
enum StudyMode { all, hideTx, hideKo }

/// 외운 단어·문장 저장소 (원문 키, Prefs 영구 저장).
class MemorizedStore {
  MemorizedStore._();
  static const _key = 'memorized_words';
  static final Set<String> _set = {};
  static final ValueNotifier<int> version = ValueNotifier(0);
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    final p = await Prefs.getInstance();
    _set.addAll((p.getStringList(_key) ?? const <String>[]).map(currentWord)); // 표기를 고친 낱말도 외운 표시가 남게
    _loaded = true;
    version.value++;
  }

  static bool contains(String key) => _set.contains(key);

  static Future<void> toggle(String key) async {
    if (!_set.remove(key)) _set.add(key);
    version.value++;
    final p = await Prefs.getInstance();
    await p.setStringList(_key, _set.toList());
  }
}
