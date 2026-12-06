import 'package:main_app/utility/friendly_error.dart';
import 'package:flutter/material.dart';
import 'package:main_app/screens/product_page/coming_soon_popup.dart';
import 'package:main_app/services/subscription_service.dart';
import 'package:main_app/utility/english_to_persian_number.dart';
import 'constants.dart';

const _perks = [
  'آنالیز کامل سلامت بدون محدودیت',
  'جایگزین سالم‌تر با هوش مصنوعی',
  'هشدار همه‌ی بیماری‌ها + تاریخچه',
  'مقایسه و رتبه‌ی شخصی نامحدود',
  'داشبورد هفتگی و ماهانه',
];

String _toman(int v) {
  final s = v
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return toPersianNumber('$s تومان');
}

void showSubscriptionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => const _PlansSheet(),
  );
}

class _PlansSheet extends StatefulWidget {
  const _PlansSheet();
  @override
  State<_PlansSheet> createState() => _PlansSheetState();
}

class _PlansSheetState extends State<_PlansSheet> {
  List<PlanOption>? _plans;
  String? _selected; // plan code
  String? _error;
  bool _loading = false;
  PlanOption? _bought;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    setState(() => _error = null);
    try {
      final plans = await SubscriptionService.fetchPlans();
      if (!mounted) return;
      setState(() {
        _plans = plans;
        _selected = plans
            .firstWhere((p) => p.isDefault, orElse: () => plans.first)
            .code;
      });
    } catch (_) {
      if (mounted)
        setState(() =>
            _error = 'دریافت طرح‌ها ممکن نشد. اتصال اینترنت را بررسی کنید.');
    }
  }

  // No real gateway yet: the server's test provider would grant Pro for free.
  static const bool _paymentReady = false;

  Future<void> _buy() async {
    if (!_paymentReady) {
      await ComingSoonPopup.show(
        context,
        title: 'خرید اشتراک',
        message: 'پرداخت آنلاین به‌زودی در سالمینا فعال می‌شود.',
      );
      return;
    }
    final plan = _plans!.firstWhere((p) => p.code == _selected);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final paymentUrl = await SubscriptionService.checkout(plan.code);
      if (!mounted) return;
      if (paymentUrl != null) {
        // TODO(payment gateway): open [paymentUrl] (needs url_launcher), then call
        // POST /subscriptions/payments/:id/verify when the user returns.
        setState(() {
          _loading = false;
          _error = 'درگاه پرداخت هنوز متصل نشده است.';
        });
        return;
      }
      setState(() {
        _loading = false;
        _bought = plan;
      });
    } catch (_) {
      if (mounted)
        setState(() {
          _loading = false;
          _error = 'خرید انجام نشد. دوباره تلاش کنید.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: _bought != null ? _success(context) : _body(context),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final plans = _plans;
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('اشتراک سالمینا Pro',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 4),
          for (final p in _perks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                const Icon(Icons.check_circle, color: salminaGreen, size: 18),
                const SizedBox(width: 8),
                Text(p,
                    style:
                        const TextStyle(fontSize: 14, color: salminaGreyText)),
              ]),
            ),
          const SizedBox(height: 12),
          if (plans == null && _error == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child:
                  Center(child: CircularProgressIndicator(color: salminaGreen)),
            ),
          if (plans == null && _error != null)
            Center(
                child: TextButton(
                    onPressed: _loadPlans, child: const Text('تلاش مجدد'))),
          if (plans != null) ...[
            for (final p in plans) _option(p),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(friendlyError(_error),
                    style: const TextStyle(color: salminaRed, fontSize: 13)),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _buy,
                style: ElevatedButton.styleFrom(
                  backgroundColor: salminaGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(
                        'خرید اشتراک ${plans.firstWhere((p) => p.code == _selected).title}',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 17)),
              ),
            ),
          ],
        ]);
  }

  String _tagFor(PlanOption p) {
    final parts = <String>[
      if (p.tag != null) p.tag!,
      if (p.discountPercent > 0)
        '${toPersianNumber('${p.discountPercent}')}٪ تخفیف',
    ];
    return parts.join(' · ');
  }

  Widget _option(PlanOption p) {
    final sel = p.code == _selected;
    final tag = _tagFor(p);
    return GestureDetector(
      onTap: () => setState(() => _selected = p.code),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: sel ? const Color(0xFFE8F5E9) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: sel ? salminaGreen : salminaLightGreyBorder,
              width: sel ? 2 : 1),
        ),
        child: Row(children: [
          Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
              color: sel ? salminaGreen : Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(
                  '${p.months > 1 ? '≈' : ''}${_toman(p.pricePerMonth)} در ماه',
                  style: const TextStyle(fontSize: 12, color: salminaIconGrey)),
              if (tag.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD7EFD9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(tag,
                      style: const TextStyle(
                          color: salminaGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ]),
          ),
          const SizedBox(width: 8),
          Text(_toman(p.price),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }

  Widget _success(BuildContext context) {
    final p = _bought!;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(height: 16),
      const Icon(Icons.check_circle, color: salminaGreen, size: 72),
      const SizedBox(height: 12),
      const Text('پرداخت موفق',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text(
          'اشتراک ${p.title} (${toPersianNumber('${p.months}')} ماه) برای شما فعال شد.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: salminaGreyText)),
      const SizedBox(height: 24),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: salminaGreen,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text('متوجه شدم',
              style: TextStyle(color: Colors.white, fontSize: 17)),
        ),
      ),
    ]);
  }
}
