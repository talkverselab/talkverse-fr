import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/pane.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../main.dart';
import '../widgets/fr_decor.dart';
import 'about_screen.dart';
import 'alphabet_chart_screen.dart';
import 'l0_course_screen.dart';
import 'sense_course_screen.dart';
import 'chunk_search_screen.dart';
import 'conversation_screen.dart';
import 'curriculum_screen.dart';
import 'custom_script_screen.dart';
import 'dialogue_screen.dart';
import 'episode_screen.dart';
import 'grammar_lesson_screen.dart';
import 'profile_screen.dart';
import 'sentence_flashcard_screen.dart';
import 'speaking_practice_screen.dart';
import 'achievement_screen.dart';
import 'topic_vocab_screen.dart';
import 'verb_screen.dart';
import 'word_flashcard_screen.dart';
import 'word_freq_screen.dart';
import '../core/l10n.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

/// 아래 탭 번호 — 홈의 달성률 요약 띠가 「달성률」 탭으로 옮길 때 쓴다.
final ValueNotifier<int> mainTab = ValueNotifier<int>(0);
const kAchievementTab = 2;

class _MainScreenState extends State<MainScreen> {
  int get _index => mainTab.value;
  set _index(int i) => mainTab.value = i;

  void _onTab() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    mainTab.addListener(_onTab);
  }

  @override
  void dispose() {
    mainTab.removeListener(_onTab);
    super.dispose();
  }

  static const List<Widget> _screens = [
    HomeScreen(),
    ConversationScreen(),
    AchievementScreen(),
    ProfileScreen(),
  ];

  static List<NavigationDestination> get _tabs => [
    NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: tr('홈')),
    NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: tr('학습')),
    NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: tr('달성률')),
    NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: tr('프로필')),
  ];

  final _pane = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // 뜻풀이 묶음이 새로 오면 탭 화면을 새로 만든다(새 설치에서 화면 언어를 고른 직후 홈 제목이 한국어로 남던 것)
    final stack = ValueListenableBuilder<int>(
      valueListenable: UiLang.contentRev,
      builder: (_, rev, _) => KeyedSubtree(key: ValueKey(rev), child: IndexedStack(index: _index, children: _screens)),
    );
    // 폰(한 화면): 하단 탭 + 내용 전체 화면
    if (!isWide(context)) {
      return Scaffold(
        body: stack,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => _index = i,
          destinations: _tabs,
        ),
      );
    }
    // 넓은 화면(아이패드·태블릿·폴드 펼침): 레일 + 왼쪽 칸(탭 화면) | 오른쪽 칸(연 화면) — 일본어앱 main_screen 과 같은 구조(2026-11-02).
    // 회화 재생·카드 같은 학습은 openFull 로 전체 화면.
    final w = MediaQuery.sizeOf(context).width;
    final left = (w * 0.34).clamp(300.0, 440.0);
    final tabs = _tabs;
    return Pane(
      navKey: _pane,
      child: NavigatorPopHandler(
        onPopWithResult: (_) => _pane.currentState?.maybePop(),
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => _index = i,
                  labelType: w >= 900 ? NavigationRailLabelType.all : NavigationRailLabelType.selected,
                  backgroundColor: AppColors.washiDeep,
                  indicatorColor: AppColors.beni.withValues(alpha: 0.12),
                  selectedIconTheme: const IconThemeData(color: AppColors.beniDeep),
                  unselectedIconTheme: const IconThemeData(color: AppColors.muted),
                  selectedLabelTextStyle: const TextStyle(color: AppColors.beni, fontSize: 11, fontWeight: FontWeight.w600),
                  unselectedLabelTextStyle: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
                  destinations: [
                    for (final t in tabs)
                      NavigationRailDestination(icon: t.icon, selectedIcon: t.selectedIcon, label: Text(t.label)),
                  ],
                  // 레일 맨 아래 「앱 소개」(사용자 지시 2026-11-07)
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: InkWell(
                          onTap: () => openPane(context, (_) => const AboutScreen()),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.info_outline, color: AppColors.muted, size: 22),
                                const SizedBox(height: 4),
                                Text(tr('앱 소개'), style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
                SizedBox(width: left, child: stack),
                const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
                Expanded(
                  child: ClipRect(
                    child: Navigator(
                      key: _pane,
                      onGenerateInitialRoutes: (_, _) => [MaterialPageRoute(builder: (_) => const _PanePlaceholder())],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 오른쪽 칸이 비어 있을 때.
class _PanePlaceholder extends StatelessWidget {
  const _PanePlaceholder();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TileBadge(text: 'FR', size: 56, color: AppColors.francais),
              const SizedBox(height: 14),
              Text(
                tr('왼쪽에서 고르면 여기에 열립니다 · 회화 재생·카드는 전체 화면'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cal,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, height: 260, child: MeshBackdrop()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Text(
                                'Bonjour !',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.tinta,
                                  letterSpacing: -1,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text('👋', style: TextStyle(fontSize: 22)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr('오늘도 한 걸음'),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.tintaLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 연속 일수 — 달성률 기록에서(공부한 날이 없으면 0)
                    AchBuilder(builder: (context, s) => StreakChip(days: s?.streak ?? 0)),
                    const SizedBox(width: 8),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.cal,
                        border: Border.all(color: AppColors.gualda),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: AppColors.rojo, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // 달성률 요약 띠(베트남어 기준 2026-12-03) — 누르면 달성률 탭
                AchSummaryCard(onTap: () => mainTab.value = kAchievementTab),
                const SizedBox(height: 14),
                // 토크버스 커리큘럼(전 언어 공통, 2026-11-22)
                const CurriculumHomeCard(),
                const SizedBox(height: 18),
                Text(
                  tr('오늘의 학습'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.rojo,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 8),
                const _TodayMission(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    SolMark(size: 22),
                    SizedBox(width: 8),
                    Text(
                      tr('메인 메뉴'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.tinta,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _MenuGrid(),
                const SizedBox(height: 28),
                const BandDivider(),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    tr('프랑스어유니버스 · 2026'),
                    style: TextStyle(
                      color: AppColors.tintaLight,
                      fontSize: 11,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 홈 '오늘의 학습' — 첫 미완료 에피소드와 실제 진행도 연결.
class _TodayMission extends StatefulWidget {
  const _TodayMission();

  @override
  State<_TodayMission> createState() => _TodayMissionState();
}

class _TodayMissionState extends State<_TodayMission> {
  EpisodeMeta? _meta;
  int _learned = 0;
  int _total = 40;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await EpisodeCatalog.instance.ensureLoaded();
    final all = EpisodeCatalog.instance.all;
    if (all.isEmpty) return;
    final turns = await appDb.select(appDb.turns).get();
    final progress = await appDb.select(appDb.userProgress).get();
    final learnedIds = progress.where((p) => p.learned).map((p) => p.turnId).toSet();
    for (final meta in all) {
      final epTurns = turns
          .where((t) => t.level == meta.level && t.episodeId == meta.id)
          .toList();
      final total = epTurns.length;
      final learned = epTurns.where((t) => learnedIds.contains(t.id)).length;
      if (total == 0 || learned < total || meta == all.last) {
        if (mounted) {
          setState(() {
            _meta = meta;
            _learned = learned;
            _total = total == 0 ? 40 : total;
          });
        }
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = _meta;
    if (meta == null) return const SizedBox(height: 120);
    final ratio = _total == 0 ? 0.0 : _learned / _total;
    return InkWell(
      onTap: () async {
        await openPane(context, (_) => EpisodeScreen(meta: meta));
        _load();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.rojoDeep, AppColors.rojo],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x1A32325D), blurRadius: 5, offset: Offset(0, 2), spreadRadius: -1),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${meta.level} · ${tr(meta.title)}',
              style: const TextStyle(
                color: AppColors.cal,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${meta.emoji} ${tr('L1 회화')}',
              style: TextStyle(color: AppColors.cal.withValues(alpha: 0.85), fontSize: 12),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: AppColors.rojoDeep,
                color: AppColors.gualdaBright,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$_learned / $_total${tr('턴')}',
              style: const TextStyle(color: AppColors.cal, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// 홈 메뉴 — UX/UI 시안 01 묶음에 일본어앱 순서(사용자 지시 2026-11-07): 문법·소리 / 회화 / 단어 / 참고,
/// 준비중(성·수·발음)은 타일 대신 묶음 끝 한 줄, 비어 있는 단어 메뉴는 「준비 중」 꼬리표.
class _MenuGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final groups = <(String, List<_MenuItem>)>[
      (tr('정규과정'), [
        _MenuItem(label: tr('자주 쓰는 문장'), sub: tr('하루 20문장 · 누적 복습'), badge: '💬', color: AppColors.beni, // 화면에 L0·S1 같은 안쪽 코드를 쓰지 않는다(외부 리뷰 12-13)
          ach: 'l0',
          builder: (_) => const L0CourseScreen()),
        _MenuItem(label: tr('언어감각 익히기'), sub: tr('관사부터 차례로 · 대화 통째로 외우기'), badge: '💡', color: AppColors.ai,
          ach: 'sense',
          builder: (_) => const SenseCourseScreen()),
      ]),
      (tr('기초'), [
        _MenuItem(label: tr('알파벳과 발음'), sub: tr('Alphabet · 비모음 · 연음'), badge: 'Aa', color: AppColors.francais,
          ach: 'alpha',
          builder: (_) => const AlphabetChartScreen()),
      ]),
      (tr('문법·소리'), [
        _MenuItem(label: tr('문법'), sub: 'Grammaire', badge: 'G', color: AppColors.rojoDeep,
          ach: 'grammar',
          builder: (_) => const GrammarHubScreen()),
        _MenuItem(label: tr('동사 활용'), sub: 'Conjugaison', badge: 'V', color: AppColors.irregular, soon: true, // 프랑스어 동사 자료가 아직 없다(verbs_core.json 빈 목록) — 자료가 생기면 soon 을 뺀다
          ach: 'verbs',
          builder: (_) => const VerbScreen()),
      ]),
      (tr('회화'), [
        _MenuItem(label: tr('회화'), sub: 'Conversation', badge: 'Ch', color: AppColors.beni,
          ach: 'dlg',
          builder: (_) => const DialogueHomeScreen()),
        // AI 회화 작성(일본어앱 맞춤 회화) — 작성기가 켜지고 사용자가 정할 때까지 숨김(kCustomScriptLive=false, 2026-11-22)
        if (kCustomScriptLive)
          _MenuItem(label: tr('맞춤 회화 만들기'), sub: tr('주제·상황·레벨 → 나만의 1편 · 첫 편 무료'), badge: '✨', color: AppColors.kinDeep,
            builder: (_) => const CustomScriptScreen()),
        _MenuItem(label: tr('문장 말하기'), sub: tr('한글 보고 프랑스어로 · 10초/5초/2초'), badge: '🎙', color: AppColors.rojo,
          ach: 'speak',
          builder: (_) => const SpeakingPracticeScreen()),
        _MenuItem(label: tr('문장 카드'), sub: 'Phrases', badge: 'S', color: AppColors.tinta,
          ach: 'cards',
          builder: (_) => const SentenceFlashcardScreen()),
      ]),
      (tr('단어'), [
        _MenuItem(label: tr('자주 쓰는 단어'), sub: tr('많이 쓰는 순서로 20개씩'), badge: 'F', color: AppColors.francais,
          ach: 'cliff',
          builder: (_) => const WordFreqScreen()),
        _MenuItem(label: tr('단어'), sub: 'Vocabulaire', badge: 'W', color: AppColors.oliva, soon: true,
          builder: (_) => const TopicVocabScreen()),
        _MenuItem(label: tr('표현'), sub: 'Expression', badge: 'E', color: AppColors.rojoLight, soon: true,
          builder: (_) => TopicVocabScreen(
              title: tr('주제별 표현'),
              asset: 'assets/data/vocab/travel_expressions.json')),
        _MenuItem(label: tr('단어 카드'), sub: 'Cartes', badge: 'R', color: AppColors.gualdaDeep, soon: true,
          builder: (_) => const WordFlashcardScreen()),
      ]),
      (tr('참고'), [
        _MenuItem(label: tr('청크 검색'), sub: 'Recherche', badge: '🔍', color: AppColors.gualdaDeep,
          builder: (_) => const ChunkSearchScreen()),
      ]),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 데이터가 빈 메뉴(soon)는 데이터가 생길 때까지 안 보인다(2026-11-22 심사 — 「준비 중」 자리표시는 미완성으로 보인다)
        for (final (title, items) in [
          for (final (t, its) in groups)
            if (its.any((i) => !i.soon)) (t, its.where((i) => !i.soon).toList()),
        ]) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
            child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 150, // 고정 높이 — 아이패드 왼쪽 좁은 칸(300~440)에서 비율로 잡으면 아래가 넘친다
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _MenuTile(item: items[i]),
          ),
          if (_showComingSoon && title == tr('문법·소리'))
            // 준비중 메뉴는 타일 대신 한 줄(시안 01 §2) — 심사 빌드에서는 끔(2026-11-22), 성·수 화면이 생기면 켠다
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
                Text(tr('곧 열려요'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                for (final (label, t) in [(tr('성·수'), tr('성·수 일치'))])
                  InkWell(
                    onTap: () => openPane(context, (_) => _ComingSoon(title: t)),
                    child: Text('· $label', style: const TextStyle(fontSize: 12, color: AppColors.muted, decoration: TextDecoration.underline)),
                  ),
              ]),
            ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

/// 「곧 열려요 · 성·수」 줄 — 내용이 생길 때까지 끔(2026-11-22 통합 앱 심사).
const _showComingSoon = false;

class _MenuItem {
  final String label;
  final String sub;
  final String badge;
  final Color color;
  final WidgetBuilder builder;
  final bool soon; // 데이터가 비어 있음 — 타일에 「준비 중」 꼬리표
  final String? ach; // 달성률 갈래 — 있으면 칸 오른쪽 위에 동그란 달성률
  _MenuItem({
    required this.label,
    required this.sub,
    required this.badge,
    required this.color,
    required this.builder,
    this.soon = false,
    this.ach,
  });
}

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openPane(context, item.builder),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cal,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gualda),
          boxShadow: const [
            BoxShadow(color: Color(0x1A32325D), blurRadius: 5, offset: Offset(0, 2), spreadRadius: -1),
            BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1), spreadRadius: -1),
          ],
        ),
        child: Stack(children: [
          if (item.ach != null)
            Positioned(top: 6, right: 6, child: AchBuilder(builder: (context, s) => AchRing(s?.area(item.ach!), size: 24))),
          Center(child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TileBadge(text: item.badge, size: 44, color: item.color),
              const SizedBox(height: 8),
              // 이름이 긴 언어(영어 등)에서 두 줄이 되어도 칸(높이 150)을 넘지 않게 줄 수를 묶는다
              // 칸 폭보다 긴 낱말(Pronunciation·Klippenwörter 등)은 낱말 중간에서 끊지 않고 글자를 줄인다(uk 12-10)
              _WordFitText(item.label),
              const SizedBox(height: 2),
              Flexible(child: Text(
                item.soon ? tr('준비 중') : item.sub,
                style: TextStyle(fontSize: 10, color: item.soon ? AppColors.beni : AppColors.tintaLight),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )),
            ],
          ),
        )),
        ]),
      ),
    );
  }
}

/// 타일 이름 — 두 줄까지, 가장 긴 낱말 하나가 칸 폭에 들어가도록 글자 크기를 줄인다(최소 9).
class _WordFitText extends StatelessWidget {
  final String text;
  const _WordFitText(this.text);

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        const base = TextStyle(fontSize: 13, height: 1.15, fontWeight: FontWeight.w600, color: AppColors.tinta);
        var size = 13.0;
        if (c.maxWidth.isFinite) {
          final scaler = MediaQuery.textScalerOf(context);
          var widest = 0.0;
          for (final w in text.split(RegExp(r'\s+'))) {
            if (w.isEmpty) continue;
            final tp = TextPainter(text: TextSpan(text: w, style: base), textDirection: TextDirection.ltr, textScaler: scaler)..layout();
            if (tp.width > widest) widest = tp.width;
          }
          if (widest > c.maxWidth) size = (13 * c.maxWidth / widest * 0.98).clamp(9.0, 13.0);
        }
        return Text(text, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: base.copyWith(fontSize: size));
      });
}

class _ComingSoon extends StatelessWidget {
  final String title;
  const _ComingSoon({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cal,
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          tr('준비 중'),
          style: TextStyle(color: AppColors.tintaLight, letterSpacing: 2),
        ),
      ),
    );
  }
}

