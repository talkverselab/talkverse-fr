import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../data/account.dart';
import '../services/usage.dart';
import '../data/purchase.dart';
import 'custom_script_screen.dart' show kCustomScriptLive;
import '../core/theme.dart';
import '../widgets/legal_links.dart';
import 'login_screen.dart';

const _line = Color(0xFFD5DBE3);

/// 이용권 시트 — 상품 고르기 + 인앱 결제(가격표 ~/talkverse/PRICING.md, 2026-11-09 확정; 일본어앱 paywall 구조).
/// 스토어 규정: 가격·기간·자동 갱신·해지 방법을 구매 버튼 가까이, 평생은 「서비스 운영 기간 동안」, 구매 복원, 미리 선택된 상품 없음,
/// 약관·개인정보처리방침 링크. 앱 안에서 사이트 가격을 안내·유도하지 않는다.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  static Future<void> show(BuildContext context) {
    Purchase.status.value = null;
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cal,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const PaywallScreen(),
    );
  }

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String? _sel; // 미리 고르지 않는다

  @override
  void initState() {
    super.initState();
    // 창을 열 때 상품이 아직 없으면 그때 받기 시작(받는 중이면 겹치지 않고 기다림, 10초 제한 — uk 12-10)
    if (Purchase.products.value.isEmpty) Purchase.loadProducts();
  }

  String _title(Plan p) => switch ((p.bundle, p.months)) {
        (false, 1) => tr('1개월'),
        (false, 3) => tr('3개월'),
        (false, 12) => tr('1년'),
        (false, _) => tr('평생 이용권(서비스 운영 기간 동안)'),
        (true, 12) => tr('종합 패키지 1년 — 모든 언어'),
        (true, _) => tr('종합 패키지 평생 — 모든 언어(서비스 운영 기간 동안)'),
      };

  String _terms(Plan p) => p.lifetime ? tr('한 번 결제 · 자동 갱신 없음') : trf('{0}마다 자동 갱신 · 언제든 해지', [p.months == 12 ? tr('1년') : p.months == 1 ? tr('1개월') : p.months == 3 ? tr('3개월') : trf('{0}개월', [p.months])]);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
        valueListenable: Purchase.status,
        builder: (c, st, _) {
          if (st == 'done' || st == 'restored') {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (Navigator.canPop(c)) Navigator.pop(c);
            });
          }
          final busy = st == 'pending';
          return ValueListenableBuilder(
            valueListenable: Purchase.products,
            builder: (c, _, _) {
              final sel = _sel == null ? null : Purchase.plan(_sel!);
              final selPrice = sel == null ? null : Purchase.price(sel.id);
              return SafeArea(
                top: false,
                child: Stack(children: [
                SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset(context)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Padding(padding: const EdgeInsets.only(right: 40), child: Text('Talkverse', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.rojo))),
                    Text(tr('이용권 선택'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.tinta)),
                    const SizedBox(height: 10),
                    // 혜택 = PAYWALL_SPEC §2 유료 목록 그대로
                    // 화면에 보이는 이름으로(2026-12-08 uk 리뷰 — 「3스텝·S6·2단계」 같은 안쪽 이름을 쓰지 않는다)
                    // 외부 리뷰 12-13 — L2·S6 같은 안쪽 이름 대신 풀어 쓰고, 무료 범위를 따로 한 줄
                    _row(Icons.check_circle, tr('입문 다음 단계의 회화와 코스 전부')),
                    _row(Icons.check_circle, tr('문법·언어감각 뒷부분')),
                    if (kCustomScriptLive) _row(Icons.check_circle, tr('맞춤 회화 만들기')),
                    _row(Icons.check_circle, tr('로그인하면 내 다른 기기에서도')),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(tr('무료: 입문 회화와 코스 첫 단계, 알파벳·자주 쓰는 문장, 문법·언어감각 앞부분'), style: const TextStyle(fontSize: 12, color: AppColors.tintaLight)),
                    ),
                    const SizedBox(height: 10),
                    Text(tr('프랑스어'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.tintaLight)),
                    const SizedBox(height: 6),
                    // 상품을 못 불러오면 끝없이 돌지 않고 「잠시 뒤 다시 시도」+ 닫기(PAYWALL_SPEC §3)
                    ValueListenableBuilder<String>(
                      valueListenable: Purchase.productsState,
                      builder: (c, ps, _) => ps == 'failed'
                          ? Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: _line)),
                              child: Column(children: [
                                Text(tr('스토어에 연결하지 못했습니다. 잠시 뒤 다시 시도해 주세요.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.tinta, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 8),
                                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  TextButton(onPressed: Purchase.loadProducts, child: Text(tr('다시 시도'))),
                                  TextButton(onPressed: () => Navigator.maybePop(context), child: Text(tr('닫기'))),
                                ]),
                              ]),
                            )
                          : ps == 'loading'
                              ? const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
                              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                  for (final p in Purchase.plans.where((x) => !x.bundle)) _planTile(p, busy),
                                  const SizedBox(height: 8),
                                  Text(tr('종합 패키지 — Talkverse 모든 언어 앱'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.tintaLight)),
                                  const SizedBox(height: 6),
                                  for (final p in Purchase.plans.where((x) => x.bundle)) _planTile(p, busy),
                                ]),
                    ),
                    const SizedBox(height: 10),
                    if (st == 'error') Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(tr('결제를 마치지 못했습니다. 다시 시도해 주세요.'), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700))),
                    if (st == 'nothing') Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(tr('복원할 구매가 없습니다.'), style: const TextStyle(color: AppColors.tintaLight, fontWeight: FontWeight.w700))),
                    if (sel != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          sel.lifetime
                              ? trf('{0} · {1} · 한 번 결제, 자동 갱신 없음', [_title(sel), selPrice ?? ''])
                              : trf('{0} · {1} · 기간이 끝나면 같은 가격으로 자동 갱신됩니다. 갱신 24시간 전까지 해지하면 다음 결제가 되지 않습니다.', [_title(sel), selPrice ?? '']),
                          style: const TextStyle(fontSize: 12, color: AppColors.tinta, height: 1.45, fontWeight: FontWeight.w600),
                        ),
                      ),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.rojo, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54), textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900), shape: const StadiumBorder()),
                      onPressed: busy || sel == null || selPrice == null ? null : () => Purchase.buy(sel.id),
                      child: busy
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : Text(sel == null ? tr('이용권을 골라 주세요') : selPrice == null ? tr('스토어에 연결하는 중…') : '${tr('구매')} · $selPrice'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isIOS ? trf('구독 해지: 설정 → 내 이름(Apple 계정) → 구독 → {0} → 구독 취소', ['Talkverse']) : trf('구독 해지: Google Play → 프로필 → 결제 및 정기 결제 → 정기 결제 → {0} → 해지', ['Talkverse']),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.tintaLight, height: 1.4),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(shape: const StadiumBorder(), side: const BorderSide(color: _line), minimumSize: const Size.fromHeight(44)),
                      onPressed: busy ? null : () => Purchase.restore(),
                      child: Text(tr('이전 구매 복원'), style: const TextStyle(color: AppColors.tinta, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 6),
                    ValueListenableBuilder(
                      valueListenable: Account.user,
                      builder: (c, u, _) => u == null
                          ? TextButton(onPressed: () => LoginScreen.open(context), child: Text(tr('로그인하면 다른 기기에서도 이용권이 열립니다 (선택)'), style: const TextStyle(fontSize: 12.5, color: AppColors.rojo)))
                          : Text(tr('로그인됨 — 구매는 Talkverse 계정에 기록되어 다른 기기에서도 열립니다.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.tintaLight)),
                    ),
                    Text(
                      '${isIOS
                          ? tr('결제는 App Store 에서 처리됩니다. 표시 가격은 스토어 가격을 따르며 세금이 포함될 수 있습니다. 숨은 요금은 없습니다.')
                          : tr('결제는 Google Play 에서 처리됩니다. 표시 가격은 스토어 가격을 따르며 세금이 포함될 수 있습니다. 숨은 요금은 없습니다.')} ${Usage.storeRefundLine}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11, color: AppColors.tintaLight, height: 1.4),
                    ),
                    const LegalLinks(),
                  ]),
                ),
                // 오른쪽 위 닫기 — 스크롤과 상관없이 항상 보인다(외부 리뷰 12-13)
                Positioned(
                  top: 0,
                  right: 4,
                  child: IconButton(tooltip: tr('닫기'), icon: const Icon(Icons.close, color: AppColors.tinta), onPressed: () => Navigator.maybePop(c)),
                ),
                ]),
              );
            },
          );
        },
      );

  Widget _planTile(Plan p, bool busy) {
    final on = _sel == p.id;
    final price = Purchase.price(p.id); // 스토어 값만 — 못 받은 상품은 고를 수 없다
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        selected: on,
        button: true,
        label: '${_title(p)} ${price ?? ''} ${_terms(p)}',
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: busy || price == null ? null : () => setState(() => _sel = p.id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(color: on ? AppColors.rojo.withValues(alpha: 0.08) : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: on ? AppColors.rojo : _line, width: on ? 2 : 1)),
            child: Row(children: [
              Icon(on ? Icons.radio_button_checked : Icons.radio_button_off, size: 20, color: on ? AppColors.rojo : AppColors.tintaLight),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_title(p), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.tinta)),
                  Text(_terms(p), style: const TextStyle(fontSize: 11.5, color: AppColors.tintaLight)),
                ]),
              ),
              Text(price ?? '—', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.tinta)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: AppColors.rojo),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5, height: 1.35, color: AppColors.tinta, fontWeight: FontWeight.w600))),
        ]),
      );
}
