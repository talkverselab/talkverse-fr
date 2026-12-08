// 심사 준비 화면별 스크린샷(uk 12-08 공지) — 한국어 화면 한 바퀴 + 영어 화면 몇 장.
// 실행: python3 tools/pane_shots.py <UDID> <출력폴더> integration_test/review_shots_test.dart
// 단계마다 실패해도 다음 단계로 간다(찍지 못한 화면은 로그에 FAIL: 로 남는다).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/l10n.dart';
import 'package:french_universe/core/l10n_account.dart';
import 'package:french_universe/embed.dart';
import 'package:integration_test/integration_test.dart';

const _onlyEnv = String.fromEnvironment('ONLY');
final _only = _onlyEnv.isEmpty ? const <String>[] : _onlyEnv.split(',');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2200);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 1800);
  }

  Future<void> home(WidgetTester t) async {
    for (final n in find.byType(Navigator).evaluate().toList().reversed) {
      (n as StatefulElement).state is NavigatorState ? (n.state as NavigatorState).popUntil((r) => r.isFirst) : null;
    }
    await wait(t, 900);
  }

  Finder nav(String s) {
    final bar = find.byType(NavigationBar).evaluate().isNotEmpty ? find.byType(NavigationBar) : find.byType(NavigationRail);
    return find.descendant(of: bar, matching: find.text(tr(s)));
  }

  Future<void> tapText(WidgetTester t, String s, {bool raw = false, bool last = false}) async {
    final f = find.text(raw ? s : tr(s));
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(f, 250, scrollable: find.byType(Scrollable).first, maxScrolls: 40);
    }
    final target = last ? f.last : f.first;
    await t.ensureVisible(target);
    await wait(t, 500);
    await t.tap(target, warnIfMissed: false);
    await wait(t, 1500);
  }

  Future<void> step(WidgetTester t, String name, Future<void> Function() go, {bool back = true}) async {
    if (_only.isNotEmpty && !_only.any(name.startsWith)) return;
    try {
      await go();
      await shot(t, name);
    } catch (e) {
      // ignore: avoid_print
      print('FAIL:$name $e');
    }
    if (back) await home(t);
  }

  Future<void> learnMenu(WidgetTester t) async {
    await t.tap(nav('홈')); // 메인 메뉴(회화·단어·문법 …)는 홈 탭에 있다
    await wait(t, 1200);
  }

  testWidgets('review shots', timeout: const Timeout(Duration(minutes: 25)), (t) async {
    await embedInit(standalone: true);
    await t.pumpWidget(embedApp());
    await wait(t, 2500);
    // 첫 실행 흐름: 그림 내려받기 → 화면 언어 고르기 → 홈(앱을 지우고 새로 깐 기기에서)
    await shot(t, '00a_first_download');
    final later = find.textContaining(tr('나중에'));
    if (later.evaluate().isNotEmpty) {
      await t.tap(later.first);
      await wait(t, 2000);
    }
    if (find.text('Choose your language').evaluate().isNotEmpty) {
      await shot(t, '00b_first_language');
      await t.tap(find.text('한국어').first);
      await wait(t, 600);
      await t.tap(find.textContaining('OK').first);
      await wait(t, 2500);
    } else {
      await UiLang.set('ko');
      await wait(t, 2500);
    }
    await shot(t, '00c_first_home');

    Future<void> tour(String lang, {bool full = true}) async {
      await step(t, '01_home_$lang', () async => t.tap(nav('홈')));
      await step(t, '02_learn_$lang', () async => t.tap(nav('학습')));
      if (full) {
        await step(t, '03_achievements_$lang', () async => t.tap(nav('달성률')));
        await step(t, '04_l0_sentences_$lang', () async {
          await learnMenu(t);
          await tapText(t, 'L0 자주 쓰는 문장');
        });
      }
      await step(t, '05_conversation_list_$lang', () async {
        await learnMenu(t);
        await tapText(t, 'Conversation', raw: true);
      }, back: false);
      await step(t, '06_old_dialogue_$lang', () async {
        await tapText(t, '친구');
        await tapText(t, '이름이 뭐였더라');
      });
      await step(t, '07_new_dialogue_$lang', () async {
        await learnMenu(t);
        await tapText(t, 'Conversation', raw: true);
        await tapText(t, '만남');
        await tapText(t, '파티에서 처음 만난 카미유가 내 이름을 자꾸 잊어버린다');
      });
      await step(t, '08_words_$lang', () async {
        await learnMenu(t);
        await tapText(t, '절벽 단어');
      }, back: false);
      await step(t, '09_word_card_$lang', () async {
        await t.tap(find.text('le').first, warnIfMissed: false);
        await wait(t, 1500);
      });
      if (full) {
        await step(t, '10_alphabet_$lang', () async {
          await learnMenu(t);
          await tapText(t, '알파벳과 발음');
        });
        await step(t, '11_sense_$lang', () async {
          await learnMenu(t);
          await tapText(t, '언어감각 익히기');
        });
        await step(t, '12_grammar_$lang', () async {
          await learnMenu(t);
          await tapText(t, '문법');
        });
        await step(t, '13_verbs_$lang', () async {
          await learnMenu(t);
          await tapText(t, '동사 활용');
        });
        await step(t, '14_speaking_$lang', () async {
          await learnMenu(t);
          await tapText(t, '문장 말하기');
        });
        await step(t, '15_sentence_cards_$lang', () async {
          await learnMenu(t);
          await tapText(t, '문장 카드');
        });
        await step(t, '16_custom_dialogue_$lang', () async {
          await learnMenu(t);
          await tapText(t, '맞춤 회화 만들기');
        });
        await step(t, '17_chunk_search_$lang', () async {
          await learnMenu(t);
          await tapText(t, '청크 검색');
        });
        await step(t, '18_profile_$lang', () async => t.tap(nav('프로필')));
        await step(t, '19_ui_language_$lang', () async {
          await t.tap(nav('프로필'));
          await wait(t, 1000);
          await tapText(t, '화면 언어');
        });
        await step(t, '20_login_$lang', () async {
          await t.tap(nav('프로필'));
          await wait(t, 1000);
          await tapText(t, ta('로그인'), raw: true);
        });
      }
      await step(t, '21_paywall_$lang', () async {
        await t.tap(nav('프로필'));
        await wait(t, 1000);
        await tapText(t, ta('이용권'), raw: true);
      });
      await step(t, '22_locked_dialogue_$lang', () async {
        await learnMenu(t);
        await tapText(t, 'Conversation', raw: true);
        final f = find.text(tr('친구'));
        await t.scrollUntilVisible(find.text(tr('친구')).at(2), 300, scrollable: find.byType(Scrollable).first, maxScrolls: 60);
        await t.ensureVisible(f.at(2));
        await t.tap(f.at(2), warnIfMissed: false);
        await wait(t, 1500);
        await tapText(t, '보낼 사람을 잘못 골랐다');
      });
    }

    await tour('ko');
    await UiLang.set('en');
    await wait(t, 3000);
    await home(t);
    await shot(t, '00_download_en');
    final later2 = find.textContaining(tr('나중에'));
    if (later2.evaluate().isNotEmpty) {
      await t.tap(later2.first);
      await wait(t, 2000);
    }
    await tour('en', full: false);
  });
}
