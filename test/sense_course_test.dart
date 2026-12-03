import 'package:flutter_test/flutter_test.dart';

import 'package:french_universe/screens/sense_course_screen.dart';

/// 언어감각 과정(프랑스어 10급) — 데이터를 읽고, 외울 대화의 {글자|번호} 가 프랑스어·한국어에서 짝을 이루는지.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('10급을 읽고 표시 번호가 양쪽에 같다', () async {
    final d = await SenseCourse.load();
    expect((d['levels'] as List).length, 10);
    final mark = RegExp(r'\|(\d+)\}');
    for (final (_, ls) in SenseCourse.flat(d)) {
      if (ls['kind'] != 'memorize') continue;
      for (final s in (ls['sentences'] as List).cast<Map<String, dynamic>>()) {
        final a = mark.allMatches(s['fr'] as String).map((m) => m[1]).toSet();
        final b = mark.allMatches(s['ko'] as String).map((m) => m[1]).toSet();
        expect(a, b, reason: s['fr'] as String);
        expect(plainMarked(s['fr'] as String).contains('{'), isFalse);
      }
    }
  });

  test('읽어 둔 원고를 버리면 다시 읽는다', () async {
    final a = await SenseCourse.load();
    expect(identical(a, await SenseCourse.load()), isTrue);
    SenseCourse.clear();
    expect(identical(a, await SenseCourse.load()), isFalse);
  });

  test('세션 번호는 원고 차례 — 세션을 끼우거나 늘려도 차례대로(번호가 코드에 박혀 있지 않다)', () async {
    SenseCourse.clear();
    final d = await SenseCourse.load();
    addTearDown(SenseCourse.clear);
    final before = SenseCourse.flat(d).length;
    final levels = d['levels'] as List;
    levels.insert(0, {
      'id': 'L99',
      'title': '새 세션',
      'lessons': [
        {'id': 'L99-talk', 'title': '새 세션', 'kind': 'memorize', 'video': '', 'sentences': []},
      ],
    });
    final all = SenseCourse.flat(d);
    expect(all.length, before + 1);
    expect(sensePos(all, all.first.$1), 1);
    expect(sensePos(all, all.last.$1), SenseCourse.levels(d).length);
  });

  test('영상 자리 — 원고의 video 가 먼저, 없으면 회차 id 에서. 재생 주소에 파일 지문', () {
    const root = ServerLessonVideo.root;
    expect(root, 'https://auth.talkverse.uk/art/video/fr/');
    expect(ServerLessonVideo.urlFor('L3-talk'), '${root}sense_L3.mp4');
    expect(ServerLessonVideo.urlFor('L3-talk', 'sense_L7'), '${root}sense_L7.mp4');
    expect(ServerLessonVideo.urlFor('L3-talk', 'https://x/y.mp4'), 'https://x/y.mp4');
    expect(ServerLessonVideo.urlFor('L3-ref'), isNull);
    expect(ServerLessonVideo.playUrl('${root}sense_L3.mp4', {'etag': '"abc-123def456789"'}), '${root}sense_L3.mp4?v=abc123def456');
    expect(ServerLessonVideo.playUrl('${root}sense_L3.mp4', {'content-length': '1024'}), '${root}sense_L3.mp4?v=1024');
    expect(ServerLessonVideo.playUrl('${root}sense_L3.mp4', const {}), '${root}sense_L3.mp4');
  });
}
