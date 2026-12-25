import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../core/embed_env.dart';

/// 레마 단어장 — 자국 작품 자막 레마 순위 2,500(`assets/data/vocab/lemmas_fr.csv`, talkversehanja `talkverse_art/words/fr.csv` 와 같은 파일).
/// 문장 레마 칩(일본어앱 `WordService.byLemmas`)이 쓴다. 열: rank,word,reading,ko,en,pos,level,picturable.
class WordEntry {
  final int rank;
  final String word, ko, en, pos, level;
  final bool picturable;

  /// 가르치지 않는 낱말(비속어) — 절벽 단어 목록에만 「제외 — 비속어」로 보이고 카드·퀴즈·레마 칩·달성률 분모에는 들지 않는다.
  final bool excluded;
  const WordEntry({required this.rank, required this.word, required this.ko, required this.en, required this.pos, required this.level, required this.picturable, this.excluded = false});
  String get gloss => ko;
}

/// 12+ 등급 — 퀴즈·카드·레마 칩에 내보내지 않는 비속어(단어장 파일은 한자 프로젝트와 공용이라 여기서 거른다, 출시 심사 점검 2026-11-23).
/// 2026-12-03 베트남어 기준: 절벽 단어 **목록**에서는 지우지 않고 「제외 — 비속어」로 흐리게 보여 준다([WordService.excluded]). 그 밖은 그대로 뺀다.
const kHiddenWords = {
  'putain', 'merde', 'foutre', 'con', 'conne', 'connard', 'connasse', 'cul', 'bordel', 'pute', 'chier', 'salope', 'enculé', 'encule', 'enculer', 'salaud', 'salopard', 'garce',
  'niquer', 'nique', 'bite', 'couille', 'couilles', 'branler', 'pédé', 'enfoiré', 'bâtard', 'emmerder', 'chiant', 'gueule',
};

bool isExcludedWord(String word) => kHiddenWords.contains(word.trim().toLowerCase());

/// 목록을 [size]개씩 묶는다 — 제외 낱말은 개수에 세지 않고 앞 낱말이 든 묶음에 붙인다(묶음 구성은 제외 낱말을 숨기던 때와 같다).
List<List<T>> chunkTeachable<T>(List<T> items, bool Function(T) excluded, int size) {
  final out = <List<T>>[];
  var n = 0;
  for (final it in items) {
    final x = excluded(it);
    if (out.isEmpty || (!x && n >= size)) {
      out.add(<T>[]);
      n = 0;
    }
    out.last.add(it);
    if (!x) n++;
  }
  return out;
}

class WordService {
  WordService._();
  static final WordService instance = WordService._();

  final Map<String, WordEntry> _byWord = {};
  final List<WordEntry> _excluded = [];
  Future<void>? _loading;

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString(assetPath('assets/data/vocab/lemmas_fr.csv'));
      final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(raw);
      for (var i = 1; i < rows.length; i++) {
        final r = rows[i];
        if (r.length < 8) continue;
        final w = '${r[1]}'.trim();
        if (w.isEmpty || _byWord.containsKey(w)) continue;
        if (isExcludedWord(w)) {
          if (_excluded.every((e) => e.word != w)) {
            _excluded.add(WordEntry(rank: int.tryParse('${r[0]}') ?? 0, word: w, ko: '', en: '', pos: '${r[5]}', level: '${r[6]}', picturable: false, excluded: true));
          }
          continue;
        }
        _byWord[w] = WordEntry(
          rank: int.tryParse('${r[0]}') ?? 0,
          word: w,
          ko: '${r[3]}',
          en: '${r[4]}',
          pos: '${r[5]}',
          level: '${r[6]}',
          picturable: '${r[7]}' == 'Y',
        );
      }
    } catch (_) {}
  }

  /// 기본형으로 단어장 항목 찾기 — 문장 레마 칩용. 반환: 기본형 → 단어.
  Future<Map<String, WordEntry>> byLemmas(Iterable<String> bases) async {
    await ensureLoaded();
    return {for (final b in bases) if (_byWord[b] != null) b: _byWord[b]!};
  }

  /// 가르치는 단어 전부 — 카드·퀴즈·달성률이 쓴다(제외 낱말 없음).
  Iterable<WordEntry> get all => _byWord.values;

  /// 제외 낱말(뜻은 싣지 않는다) — 절벽 단어 목록에서만 흐리게 보여 준다.
  List<WordEntry> get excluded => List.unmodifiable(_excluded);

  int get count => _byWord.length;
}
