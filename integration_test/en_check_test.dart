// 영어 화면 네 곳 확인(uk 12-10 EN_SCREEN_CHECK) — 화면 언어 영어로 언어감각·동사 활용·커리큘럼·알파벳과 발음을 찍는다.
// 실행: python3 tools/pane_shots.py <아이폰 UDID> <출력폴더> integration_test/en_check_test.dart
// 컷마다 화면에 남은 한글을 `HANGUL:<컷>:<글>` 로 찍는다(로그에서 grep). 본보기 = ~/talkverse/english 의 같은 이름 테스트.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:french_universe/core/l10n.dart';
import 'package:french_universe/embed.dart';
import 'package:french_universe/screens/alphabet_chart_screen.dart';
import 'package:french_universe/screens/curriculum_screen.dart';
import 'package:french_universe/screens/sense_course_screen.dart';
import 'package:french_universe/screens/verb_screen.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final hangul = RegExp(r'[가-힣]');

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  void scan(String name) {
    final seen = <String>{};
    for (final e in find.byType(RichText).evaluate()) {
      final s = (e.widget as RichText).text.toPlainText();
      if (hangul.hasMatch(s) && seen.add(s)) {
        // ignore: avoid_print
        print('HANGUL:$name:${s.replaceAll('\n', ' ')}');
      }
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 1800);
    scan(name);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2500);
  }

  Future<void> step(String name, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      // ignore: avoid_print
      print('SKIP:$name $e');
    }
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> back(WidgetTester t) async {
    while (nav(t).canPop()) {
      nav(t).pop();
      await wait(t, 500);
    }
  }

  Future<void> push(WidgetTester t, Widget w, {int ms = 3000}) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => w));
    await wait(t, ms);
  }

  testWidgets('en check', timeout: const Timeout(Duration(minutes: 15)), (t) async {
    await embedInit(standalone: true);
    await t.pumpWidget(embedApp());
    await wait(t, 2500);
    await step('download', () async {
      final later = find.textContaining(tr('나중에'));
      if (later.evaluate().isNotEmpty) {
        await t.tap(later.first);
        await wait(t, 2000);
      }
    });
    await step('pick-en', () async {
      if (find.text('Choose your language').evaluate().isEmpty) return;
      await t.tap(find.text('English').first);
      await wait(t, 600);
      await t.tap(find.textContaining('OK').first);
      await wait(t, 2500);
    });
    await UiLang.set('en');
    await wait(t, 12000); // 서버 뜻풀이 묶음 받기

    // 1) 언어감각: 목록 + 회차 본문(위 · 아래)
    await step('sense', () async {
      await push(t, const SenseCourseScreen(), ms: 4000);
      await shot(t, '01_sense_list_en');
      await back(t);
      await push(t, const SenseLessonScreen(index: 0), ms: 5000);
      await shot(t, '02_sense_lesson_en');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await wait(t, 800);
      await shot(t, '03_sense_lesson_lower_en');
      await back(t);
    });
    // 2) 어근·접사·활용 — fr 은 동사 활용만(어근·접사 사전 없음): 목록 + 펼친 항목
    await step('verbs', () async {
      await push(t, const VerbScreen(), ms: 4000);
      await shot(t, '04_verbs_list_en');
      await t.tap(find.byType(ExpansionTile).first);
      await wait(t, 1500);
      await shot(t, '05_verb_open_en');
      await back(t);
    });
    // 3) 커리큘럼
    await step('curriculum', () async {
      await push(t, const CurriculumScreen(), ms: 4000);
      await shot(t, '06_curriculum_en');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await wait(t, 800);
      await shot(t, '07_curriculum_lower_en');
      await back(t);
    });
    // 4) 글자·소리: 표 + 한 장
    await step('alphabet', () async {
      await push(t, const AlphabetChartScreen(), ms: 3000);
      await shot(t, '08_alphabet_en');
      await t.tap(find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('fr_sound_')).first);
      await wait(t, 2000);
      await shot(t, '09_sound_sheet_en');
      await back(t);
    });
  });
}
