import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/achievement_service.dart';
import '../services/dialogue_service.dart';
import 'spanish_decor.dart';

/// 편 끝 순간 연출(시안 02): 장면 컷 살짝 확대 + 강조색 한 번 + 짧은 진동, 「한 장면을 마쳤어요」. 폭죽 없음.
class EpisodeDoneOverlay extends StatefulWidget {
  final Dialogue dialogue;
  final bool firstTime;
  final VoidCallback onCards;
  final VoidCallback onClose;
  const EpisodeDoneOverlay({super.key, required this.dialogue, required this.firstTime, required this.onCards, required this.onClose});
  @override
  State<EpisodeDoneOverlay> createState() => _EpisodeDoneOverlayState();
}

class _EpisodeDoneOverlayState extends State<EpisodeDoneOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dialogue;
    final cards = AchievementService.instance.cardsOf(d.id);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final glow = Curves.easeOut.transform(_c.value);
        final fade = 1 - Curves.easeIn.transform(_c.value);
        return Stack(fit: StackFit.expand, children: [
          IgnorePointer(child: Container(color: AppColors.beni.withValues(alpha: 0.18 * fade))),
          Center(
            child: Transform.scale(
              scale: 0.96 + 0.04 * glow,
              child: Container(
                width: 360,
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.washi, border: Border.all(color: AppColors.beni, width: 1.4), borderRadius: BorderRadius.circular(18), boxShadow: kCardShadow),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('🌟', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Expanded(child: GradText(tr('한 장면을 마쳤어요'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
                  ]),
                  const SizedBox(height: 8),
                  Text('${d.emoji} ${d.title}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                  const SizedBox(height: 4),
                  Text(
                    widget.firstTime ? trf('{0} · {1} 첫 완주', [tr(DialogueService.islandKo[d.island] ?? d.island), tr(DialogueService.levelKo[d.region] ?? d.region)]) : tr('다시 들었어요 — 핵심 표현이 더 또렷해져요'),
                    style: const TextStyle(fontSize: 12, color: AppColors.sumiLight, height: 1.4),
                  ),
                  if (cards != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(trf('그림 카드 {0}/{1} 기억', [cards[0], cards[1]]), style: const TextStyle(fontSize: 12, color: AppColors.ai, fontWeight: FontWeight.w700))),
                  const SizedBox(height: 10),
                  const BrushDivider(height: 2),
                  const SizedBox(height: 10),
                  Wrap(spacing: 6, runSpacing: 6, children: [for (final e in d.expressions) Chip(label: Text(e, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.beniDeep)), backgroundColor: AppColors.beni.withValues(alpha: 0.08), side: BorderSide(color: AppColors.beni.withValues(alpha: 0.4)), visualDensity: VisualDensity.compact)]),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: widget.onCards,
                        style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, shape: const StadiumBorder()),
                        icon: const Icon(Icons.style_outlined, size: 18),
                        label: Text(tr('그림 카드로'), style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(onPressed: widget.onClose, style: OutlinedButton.styleFrom(shape: const StadiumBorder(), side: const BorderSide(color: AppColors.line)), child: Text(tr('닫기'), style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w700))),
                  ]),
                ]),
              ),
            ),
          ),
        ]);
      },
    );
  }
}
