import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;

import '../core/theme.dart';
import '../core/tr_text.dart';
import '../services/ko_reading.dart';

/// 화면 언어 고르기 — 앱을 처음 켤 때 한 번(이 앱은 로그인이 선택이라 로그인 앞에서 묻는다), 그 뒤에는 프로필 설정에서(사용자 지시 2026-12-03).
/// [onDone] 이 있으면 고른 뒤 그것을 부르고(첫 실행), 없으면 고르는 즉시 앱 전체가 새 언어로 다시 뜬다.
class UiLangSelectScreen extends StatefulWidget {
  final VoidCallback? onDone;
  const UiLangSelectScreen({super.key, this.onDone});

  @override
  State<UiLangSelectScreen> createState() => _UiLangSelectScreenState();
}

class _UiLangSelectScreenState extends State<UiLangSelectScreen> {
  late String _pick = UiLang.chosen ? UiLang.code : UiLang.guess();
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final first = widget.onDone != null;
    if (first) {
      // 첫 실행: 묶음만 읽고 다음 화면으로(앱을 다시 띄우지 않는다)
      await UiLang.set(_pick, restart: false);
      await KoReadingPrefs.load();
      if (mounted) widget.onDone!();
    } else {
      final nav = Navigator.of(context, rootNavigator: true);
      nav.popUntil((r) => r.isFirst);
      await UiLang.set(_pick, restart: false);
      await KoReadingPrefs.load(); // 한국어가 아니면 독음 숨김
      UiLang.notifier.value++; // 앱을 처음부터 다시 그린다
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.calDeep,
      appBar: widget.onDone == null ? AppBar(title: const Text('화면 언어')) : null,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // 첫 줄은 기기 언어로 짐작한 말, 둘째 줄은 영어(짐작이 틀렸을 때를 위해)
            const Text('언어를 골라 주세요', style: TextStyle(color: AppColors.beni, fontSize: 22, fontWeight: FontWeight.w900)),
            if (UiLang.code != 'en') ...[
              const SizedBox(height: 4),
              const Text('Choose your language', style: TextStyle(color: Colors.black54, fontSize: 15)),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  for (final (code, name, _) in UiLang.langs)
                    Card(
                      elevation: 0,
                      color: code == _pick ? AppColors.beni.withValues(alpha: 0.08) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: code == _pick ? AppColors.beni : Colors.black12, width: code == _pick ? 2 : 1),
                      ),
                      child: ListTile(
                        title: m.Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)), // 언어 이름은 제 글자 그대로 — 번역하지 않는다(uk 12-09 12:20)
                        trailing: code == _pick ? const Icon(Icons.check_circle_rounded, color: AppColors.beni) : null,
                        onTap: () => setState(() => _pick = code),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _busy ? null : _confirm,
                  child: m.Text(_busy ? '…' : 'OK · ${UiLang.nameOf(_pick)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
