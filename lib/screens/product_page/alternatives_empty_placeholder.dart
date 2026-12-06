import 'package:flutter/material.dart';

class AlternativesEmptyPlaceholder extends StatelessWidget {
  final bool personalized;
  /// Free quota used up, as opposed to no better product existing.
  final bool locked;
  final String? rankingProfileLabel;

  const AlternativesEmptyPlaceholder({
    super.key,
    this.personalized = false,
    this.locked = false,
    this.rankingProfileLabel,
  });

  @override
  Widget build(BuildContext context) {
    final title = locked
        ? 'سهمیه‌ی رایگان امروز تمام شد'
        : personalized
        ? 'جایگزین بهتری پیدا نشد'
        : 'محصول جایگزینی یافت نشد';

    final subtitle = _subtitle();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FBF6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8EDDE)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF7EE),
              shape: BoxShape.circle,
            ),
            child: Icon(
              locked
                  ? Icons.lock_outline
                  : personalized
                      ? Icons.verified_outlined
                      : Icons.search_off_outlined,
              size: 28,
              color: const Color(0xFF53A86E),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2933),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 13,
              height: 1.6,
              color: Color(0xFF657380),
            ),
          ),
        ],
      ),
    );
  }

  String _subtitle() {
    if (locked) return 'برای دیدن جایگزین‌های سالم‌تر، اشتراک تهیه کنید.';
    if (personalized) {
      final profile = rankingProfileLabel?.trim();
      if (profile != null && profile.isNotEmpty) {
        return 'بر اساس ملاحظات شخصی ($profile)، این محصول در خوشه خود '
            'از گزینه‌های سالم‌تر است یا جایگزین بهتری در دسترس نیست.';
      }
      return 'بر اساس ملاحظات شخصی شما، این محصول در خوشه خود '
          'از گزینه‌های سالم‌تر است یا جایگزین بهتری در دسترس نیست.';
    }
    return 'در حال حاضر محصول سالم‌تری در همین خوشه برای پیشنهاد وجود ندارد.';
  }
}
