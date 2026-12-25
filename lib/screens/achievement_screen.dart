import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/achievements.dart';

const _gold = Color(0xFFF5B800);

/// 기록이 바뀌면 다시 읽어 그리는 틀.
class AchBuilder extends StatelessWidget {
  final Widget Function(BuildContext, AchSnapshot?) builder;
  const AchBuilder({super.key, required this.builder});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: Achieve.tick,
        builder: (context, n, _) => FutureBuilder<AchSnapshot>(key: ValueKey(n), future: Achieve.cached(), builder: (context, s) => builder(context, s.data)),
      );
}

/// 동그란 달성률 — 메뉴 칸 귀퉁이에 붙인다. 다 하면 🏅.
class AchRing extends StatelessWidget {
  final AchArea? area;
  final double size;
  const AchRing(this.area, {super.key, this.size = 38});
  @override
  Widget build(BuildContext context) {
    final a = area;
    if (a == null || a.total <= 0) return SizedBox(width: size, height: size);
    final color = a.complete ? _gold : AppColors.beni;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox(width: size, height: size, child: CircularProgressIndicator(value: a.rate, strokeWidth: size * 0.09, backgroundColor: AppColors.line, color: color)),
        a.complete
            ? Text('🏅', style: TextStyle(fontSize: size * 0.42))
            : Text('${a.pct}', style: TextStyle(fontSize: size * 0.32, fontWeight: FontWeight.w800, color: a.done == 0 ? AppColors.muted : AppColors.sumi)),
      ]),
    );
  }
}

/// 홈 맨 위의 요약 띠 — 전체 달성률 · 배지 수 · 연속 일수. 누르면 달성률 탭으로.
class AchSummaryCard extends StatelessWidget {
  final VoidCallback? onTap;
  const AchSummaryCard({super.key, this.onTap});
  @override
  Widget build(BuildContext context) => AchBuilder(
        builder: (context, s) {
          if (s == null) return const SizedBox(height: 72);
          final got = [for (final b in s.badges) if (b.earned) b.emoji].take(12).join(' ');
          return InkWell(
            key: const ValueKey('ach-summary'),
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: AppColors.washi, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line), boxShadow: kCardShadow),
              child: Row(children: [
                SizedBox(
                  width: 46,
                  height: 46,
                  child: Stack(alignment: Alignment.center, children: [
                    SizedBox(width: 46, height: 46, child: CircularProgressIndicator(value: s.overall / 100, strokeWidth: 4.5, backgroundColor: AppColors.line, color: AppColors.beni)),
                    Text('${s.overall}%', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: AppColors.sumi)),
                  ]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      s.streak > 1 ? trf('배지 {0} / {1} · 🔥 {2}일 연속', [s.earned, s.badges.length, s.streak]) : trf('배지 {0} / {1}', [s.earned, s.badges.length]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.sumi),
                    ),
                    const SizedBox(height: 4),
                    Text(got.isEmpty ? tr('첫 배지를 받아 보세요') : got, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  ]),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ]),
            ),
          );
        },
      );
}

/// 달성률 탭 화면.
class AchievementScreen extends StatelessWidget {
  const AchievementScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.cal,
        appBar: AppBar(title: Text(tr('달성률'))),
        body: const AchievementPane(),
      );
}

/// 달성률 — 전체 요약 · 갈래별 막대 · 배지 20개.
class AchievementPane extends StatelessWidget {
  const AchievementPane({super.key});

  @override
  Widget build(BuildContext context) => AchBuilder(builder: (context, s) {
        if (s == null) return const Center(child: CircularProgressIndicator());
        return LayoutBuilder(
          builder: (context, box) => ListView(key: const ValueKey('ach-pane'), padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)), children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
              child: Row(children: [
                SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(alignment: Alignment.center, children: [
                    SizedBox(width: 84, height: 84, child: CircularProgressIndicator(value: s.overall / 100, strokeWidth: 8, backgroundColor: AppColors.line, color: AppColors.beni)),
                    Text('${s.overall}%', key: const ValueKey('ach-overall'), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.sumi)),
                  ]),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tr('전체 달성률'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.muted)),
                    const SizedBox(height: 6),
                    _stat('🏅', tr('배지'), '${s.earned} / ${s.badges.length}'),
                    _stat('🔥', tr('연속'), trf('{0}일', [s.streak]), key: const ValueKey('ach-streak')),
                    _stat('📅', tr('공부한 날'), trf('{0}일', [s.studyDays])),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 18),
            Text(tr('갈래별 달성률'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.muted)),
            const SizedBox(height: 8),
            for (final a in s.areas) _bar(a),
            const SizedBox(height: 18),
            Text(trf('배지 {0} / {1}', [s.earned, s.badges.length]), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.muted)),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: box.maxWidth > 560 ? 5 : 4, // 자기 칸 너비 기준(아이패드 왼쪽 좁은 칸)
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.82,
              children: [for (final b in s.badges) _badge(context, b)],
            ),
          ]),
        );
      });

  Widget _stat(String e, String k, String v, {Key? key}) => Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(children: [
          Text(e, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Expanded(child: Text(k, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight))),
          Text(v, key: key, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
        ]),
      );

  Widget _bar(AchArea a) => Container(
        key: ValueKey('ach-area-${a.key}'),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(color: AppColors.washi, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
        child: Column(children: [
          Row(children: [
            Text(a.emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(child: Text(a.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.sumi))),
            Text(a.count, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(width: 8),
            SizedBox(width: 44, child: Text(a.complete ? '🏅' : '${a.pct}%', textAlign: TextAlign.right, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: a.done == 0 ? AppColors.muted : AppColors.beniDeep))),
          ]),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: a.rate, minHeight: 7, backgroundColor: AppColors.line, color: a.complete ? _gold : AppColors.beni),
          ),
        ]),
      );

  Widget _badge(BuildContext context, AchBadge b) => InkWell(
        key: ValueKey('ach-badge-${b.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(duration: const Duration(seconds: 2), content: Text(b.earned ? trf('{0} {1} — {2} (받음)', [b.emoji, tr(b.title), tr(b.how)]) : '${b.emoji} ${tr(b.title)} — ${tr(b.how)}'))),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: b.earned ? const Color(0xFFFFF6D6) : AppColors.washiDeep,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: b.earned ? _gold : AppColors.line),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Opacity(opacity: b.earned ? 1 : 0.25, child: Text(b.emoji, style: const TextStyle(fontSize: 26))),
            const SizedBox(height: 4),
            Text(b.title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, height: 1.2, fontWeight: FontWeight.w700, color: b.earned ? AppColors.sumi : AppColors.muted)),
          ]),
        ),
      );
}
