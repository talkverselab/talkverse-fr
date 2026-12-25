import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../widgets/fr_decor.dart';

/// 그림·음성 내려받기 — 남은 개수·크기를 보이고 「지금 받기 / 나중에」를 묻는다. 누르기 전에는 받지 않는다.
/// 「나중에」·「그만 받고 앱 열기」 = 정말 멈추고 같은 판이면 켤 때 다시 묻지 않는다(사용자 2026-12-25).
/// 이어 받기 = 프로필 → 설정 → 「그림·음성 내려받기」([next] 없이 연다).
class SyncScreen extends StatefulWidget {
  final Widget? next;
  const SyncScreen({super.key, this.next});

  /// 한 번 지나가면 참 — 화면 언어를 바꿔 앱이 새로 그려져도 이 화면을 다시 보이지 않는다(uk 12-10, id 1b633d7 방식).
  static bool passed = false;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  final _sync = ContentSync.instance;
  bool _left = false;
  bool _listing = false; // 설정에서 열었는데 목록이 없어 받는 중
  bool _started = false;
  int _failed = 0;
  int _run = 0; // 몇 번째 받기인지 — 멈춘 뒤 다시 받으면 앞의 받기가 끝난 것은 무시한다

  bool get _settings => widget.next == null;

  @override
  void initState() {
    super.initState();
    if (!_sync.listed) _list();
  }

  @override
  void dispose() {
    if (_started && !_left) _sync.cancel(); // 뒤로 가기로 나가도 뒤에서 몰래 받지 않는다
    super.dispose();
  }

  Future<void> _list() async {
    setState(() => _listing = true);
    await _sync.ensureListed();
    if (mounted) setState(() => _listing = false);
  }

  Future<void> _start() async {
    final run = ++_run;
    setState(() {
      _started = true;
      _failed = 0;
    });
    await _sync.download();
    if (!mounted || _left || run != _run) return;
    final left = _sync.missing;
    if (left == 0 && !_settings) return _go();
    setState(() {
      _started = false;
      _failed = left;
    });
  }

  /// 설정에서 멈추기 — 화면은 그대로 두고 남은 개수를 보인다.
  void _stop() {
    _run++;
    _sync.cancel();
    setState(() => _started = false);
  }

  void _later() {
    _sync.later().ignore();
    _go();
  }

  void _go() {
    if (_left) return;
    _left = true;
    final next = widget.next;
    if (next == null) {
      Navigator.of(context).pop();
      return;
    }
    SyncScreen.passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => next,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  static const _note = TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5);

  Widget _primary(String label, VoidCallback onPressed) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, shape: const StadiumBorder(), minimumSize: const Size.fromHeight(48)),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  Widget _secondary(String label, VoidCallback onPressed) => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line), shape: const StadiumBorder(), minimumSize: const Size.fromHeight(46)),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  List<Widget> _ask() {
    if (_listing) return const [Center(child: CircularProgressIndicator(color: AppColors.beni))];
    if (!_sync.listed) {
      return [
        Text(tr('네트워크에 연결하지 못했습니다. 와이파이·데이터를 확인해 주세요.'), textAlign: TextAlign.center, style: _note),
        const SizedBox(height: 22),
        _primary(tr('다시 시도'), _list),
        const SizedBox(height: 10),
        _secondary(_settings ? tr('닫기') : tr('앱 열기'), _go),
      ];
    }
    if (_sync.missing == 0) {
      return [
        Text(tr('그림과 음성을 모두 받았습니다.'), textAlign: TextAlign.center, style: _note),
        const SizedBox(height: 22),
        _secondary(_settings ? tr('닫기') : tr('앱 열기'), _go),
      ];
    }
    return [
      if (_failed > 0)
        Text(trf('{0}개를 받지 못했습니다.', [_failed]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.beni, fontWeight: FontWeight.w700))
      else
        Text(tr('미리 받아 두면 그림과 음성이 기다림 없이 바로 나옵니다.'), textAlign: TextAlign.center, style: _note),
      const SizedBox(height: 12),
      Text(syncLeftLabel(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
      const SizedBox(height: 8),
      Text(tr('Wi-Fi 에서 받기를 권합니다. 모바일 데이터로 받으면 요금이 들 수 있습니다.'), textAlign: TextAlign.center, style: _note),
      if (!_settings) ...[
        const SizedBox(height: 8),
        Text(tr('「나중에」를 고르면 받지 않고 앱을 엽니다. 프로필의 설정에서 언제든 받을 수 있습니다.'), textAlign: TextAlign.center, style: _note),
      ],
      const SizedBox(height: 22),
      _primary(_failed > 0 ? tr('다시 시도') : tr('지금 받기'), _start),
      const SizedBox(height: 10),
      _settings ? _secondary(tr('닫기'), _go) : _secondary(tr('나중에'), _later),
    ];
  }

  List<Widget> _progress(SyncProgress p) => [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.washiDeep, color: AppColors.beni),
        ),
        const SizedBox(height: 10),
        Text('${p.done} / ${p.total}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 28),
        _settings ? _secondary(tr('멈추기'), _stop) : _secondary(tr('그만 받고 앱 열기'), _later),
      ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              // 작은 화면·긴 번역에서도 넘치지 않게
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ValueListenableBuilder<SyncProgress>(
                  valueListenable: _sync.progress,
                  builder: (context, p, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Center(child: GradText(tr('프랑스어유니버스'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
                    const SizedBox(height: 28),
                    Text(_started ? tr('그림·음성을 내려받는 중') : tr('그림·음성 내려받기'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                    const SizedBox(height: 14),
                    ...(_started ? _progress(p) : _ask()),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}

/// 남은 「그림 n장 · 음성 n개 · 약 nMB」 — 내려받기 화면과 설정 줄에 함께 쓴다.
String syncLeftLabel() {
  final (pictures, sounds, mb) = ContentSync.instance.estimate;
  return trf('그림 {0}장 · 음성 {1}개 · 약 {2}MB', [pictures, sounds, mb]);
}
