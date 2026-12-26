import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../core/embed_env.dart';

/// 레마 단어장 — 자국 작품 자막 레마 순위 2,500(`assets/data/vocab/lemmas_fr.csv`, talkversehanja `talkverse_art/words/fr.csv` 와 같은 파일).
/// 문장 레마 칩(일본어앱 `WordService.byLemmas`)이 쓴다. 열: rank,word,reading,ko,en,pos,level,picturable.
class WordEntry {
  final int rank;
  final String word, ko, en, pos, level;
  final bool picturable;
  const WordEntry({required this.rank, required this.word, required this.ko, required this.en, required this.pos, required this.level, required this.picturable});
  String get gloss => ko;
}

/// 12+ 등급 — 퀴즈·카드·레마 칩에 내보내지 않는 비속어(단어장 파일은 한자 프로젝트와 공용이라 여기서 거른다, 출시 심사 점검 2026-11-23).
/// 2026-12-26 사용자 결정(12세 기준): 절벽 단어 **목록**에도 보이지 않는다(12-03 의 「제외 — 비속어」 칸은 없앰). 배운 기록은 지우지 않는다.
const kHiddenWords = {
  'putain', 'merde', 'foutre', 'con', 'conne', 'connard', 'connasse', 'cul', 'bordel', 'pute', 'chier', 'salope', 'enculé', 'encule', 'enculer', 'salaud', 'salopard', 'garce',
  'niquer', 'nique', 'bite', 'couille', 'couilles', 'branler', 'pédé', 'enfoiré', 'bâtard', 'emmerder', 'chiant', 'gueule',
  'foutu', 'connerie', 'saloperie', 'déconner',
  // 사람을 깎아내리는 말·거친 말(사용자 결정 2026-12-26 「모두 빼기」)
  'pisser', 'crétin', 'abruti', 'débile', 'taré', 'imbécile',
  // 배설 낱말·거친 입말(사용자 결정 2026-12-26 「욕설·성 낱말만 빼기」)
  'péter', 'dégueulasse',
};

/// 표기를 고친 낱말(옛 글자 → 새 글자, 2026-12-26). 회화 원고의 레마와 옛 학습 기록은 옛 글자를 쓰므로 읽을 때 새 글자로 잇는다.
const kRenamedWords = {'oeil': 'œil'};
String currentWord(String word) => kRenamedWords[word] ?? word;

bool isExcludedWord(String word) => kHiddenWords.contains(word.trim().toLowerCase());

class WordService {
  WordService._();
  static final WordService instance = WordService._();

  final Map<String, WordEntry> _byWord = {};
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
        if (isExcludedWord(w)) continue;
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
    return {for (final b in bases) if (_byWord[currentWord(b)] case final w?) b: w};
  }

  /// 가르치는 단어 전부 — 카드·퀴즈·달성률이 쓴다(제외 낱말 없음).
  Iterable<WordEntry> get all => _byWord.values;

  int get count => _byWord.length;

  /// 순위 [from]~[to] 안에서 앱에 나오는 낱말 수(비속어 제외) — 앱 소개 구간표가 쓴다.
  int countBetween(int from, int to) => _byWord.values.where((w) => w.rank >= from && w.rank <= to).length;
}
