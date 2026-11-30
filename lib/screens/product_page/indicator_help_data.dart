class IndicatorHelp {
  final String title;
  final String description;

  const IndicatorHelp({required this.title, required this.description});
}

/// Help text for each nutrition indicator, sourced from the science docs:
/// - pop up .docx (indicator descriptions)
/// - نکات مثبت و منفی.pdf / محاسبات نکات مثبت و منفی.docx (Nutrient Claims + STOP thresholds)
/// - روش محاسبه کالری.docx (daily limits)
class IndicatorHelpData {
  static const _sugar = IndicatorHelp(
    title: 'شاخص قند',
    description:
        'این شاخص میزان قند ساده محصول را بر اساس هر ۱۰۰ گرم (جامدات) یا ۱۰۰ میلی‌لیتر (مایعات) نشان می‌دهد.\n\n'
        'بر اساس شاخص غذایی سازمان غذا و دارو:\n'
        '• کم قند (Low Sugar): کمتر از ۵ گرم در ۱۰۰ گرم جامد یا ۲.۵ گرم در ۱۰۰ میلی‌لیتر مایع\n'
        '• بدون قند (Free Sugar): کمتر از ۰.۵ گرم در ۱۰۰ گرم یا میلی‌لیتر\n\n'
        'سیستم STOP:\n'
        '• قند بالا: بیش از ۱۰ گرم در ۱۰۰ گرم جامد یا ۵ گرم در ۱۰۰ میلی‌لیتر مایع\n\n'
        'حد مجاز روزانه قند ساده برای فرد سالم معادل ۱۰٪ کالری روزانه است.',
  );

  static const _fat = IndicatorHelp(
    title: 'شاخص چربی',
    description:
        'این شاخص میزان چربی کل محصول را بر اساس هر ۱۰۰ گرم (جامدات) یا ۱۰۰ میلی‌لیتر (مایعات) نشان می‌دهد.\n\n'
        'بر اساس شاخص غذایی سازمان غذا و دارو:\n'
        '• کم چربی (Low Fat): کمتر از ۳ گرم در ۱۰۰ گرم جامد یا ۱.۵ گرم در ۱۰۰ میلی‌لیتر مایع\n'
        '• بدون چربی (Free Fat): کمتر از ۰.۵ گرم در ۱۰۰ گرم یا میلی‌لیتر\n\n'
        'حد مجاز روزانه چربی معادل ۳۰٪ کالری روزانه است.',
  );

  static const _salt = IndicatorHelp(
    title: 'شاخص نمک',
    description:
        'این شاخص میزان نمک محصول را بر اساس هر ۱۰۰ گرم (جامدات) یا ۱۰۰ میلی‌لیتر (مایعات) نشان می‌دهد.\n\n'
        'بر اساس شاخص غذایی سازمان غذا و دارو:\n'
        '• کم نمک (Low Salt): کمتر از ۰.۳ گرم در ۱۰۰ گرم\n'
        '• بسیار کم نمک (Very Low Salt): کمتر از ۰.۱ گرم در ۱۰۰ میلی‌لیتر\n'
        '• بدون نمک (Free Salt): کمتر از ۰.۰۱۲۵ گرم در ۱۰۰ میلی‌لیتر\n\n'
        'سیستم STOP:\n'
        '• سدیم بالا: بیش از ۱ گرم در ۱۰۰ گرم جامد یا ۰.۳ گرم در ۱۰۰ میلی‌لیتر مایع\n\n'
        'مصرف زیاد نمک می‌تواند باعث افزایش فشار خون، مشکلات کلیوی و پوکی استخوان شود.',
  );

  static const _trans = IndicatorHelp(
    title: 'شاخص اسید چرب ترانس',
    description:
        'این شاخص میزان اسید چرب ترانس محصول را نشان می‌دهد.\n\n'
        'سیستم STOP:\n'
        '• اگر چربی ترانس بیشتر از ۰ باشد، محصول حاوی چربی ترانس محسوب می‌شود و نشان‌گذاری می‌شود.\n'
        '• اگر چربی ترانس ۰ باشد، محصول بدون چربی ترانس نمایش داده می‌شود.\n\n'
        'حد مجاز روزانه اسید چرب ترانس برای افراد سالم معادل ۱٪ کالری روزانه و برای بیماران قلبی، تری‌گلیسیرید بالا، کلسترول بالا و کبد چرب ۰.۵ گرم است.',
  );

  static const _calorie = IndicatorHelp(
    title: 'شاخص کالری',
    description:
        'این شاخص میزان انرژی محصول را بر اساس هر ۱۰۰ گرم (جامدات) یا ۱۰۰ میلی‌لیتر (مایعات) نشان می‌دهد.\n\n'
        'بر اساس شاخص غذایی سازمان غذا و دارو:\n'
        '• کم‌کالری (Low Calorie): کمتر از ۴۰ کیلوکالری در ۱۰۰ گرم جامد یا ۲۰ کیلوکالری در ۱۰۰ میلی‌لیتر مایع\n'
        '• بدون کالری (Free Calorie): کمتر از ۴ کیلوکالری در ۱۰۰ میلی‌لیتر مایع\n\n'
        'سیستم STOP:\n'
        '• کالری بالا: بیش از ۲۷۵ کیلوکالری در ۱۰۰ گرم جامد یا ۷۰ کیلوکالری در ۱۰۰ میلی‌لیتر مایع\n\n'
        'حد مجاز کالری روزانه بر اساس وزن ایده‌آل، سن، جنسیت و سطح فعالیت فرد محاسبه می‌شود.',
  );

  static const _calorieFromSugar = IndicatorHelp(
    title: 'درصد کالری از قند',
    description:
        'این شاخص نشان‌دهنده سهم کالری دریافتی از قندهای ساده است.\n\n'
        'روش محاسبه: (گرم قند × ۴ ÷ کالری محصول) × ۱۰۰\n\n'
        'قندهای افزوده معمولاً کالری‌های غیر مغذی هستند و می‌توانند به چاقی و دیابت نوع ۲ منجر شوند.',
  );

  static const _calorieFromFat = IndicatorHelp(
    title: 'درصد کالری از چربی',
    description:
        'این شاخص درصد کالری حاصل از چربی را نشان می‌دهد.\n\n'
        'روش محاسبه: (گرم چربی × ۹ ÷ کالری محصول) × ۱۰۰\n\n'
        'آگاهی از این درصد به کنترل مصرف چربی و حفظ سلامت قلب و عروق کمک می‌کند.',
  );

  static const _nutrientClaims = IndicatorHelp(
    title: 'ویژگی‌های مثبت (Nutrient Claim)',
    description:
        'ادعاهای مغذی روی برچسب‌های غذایی به مصرف‌کنندگان کمک می‌کند تا اطلاعات مهمی درباره محتوای تغذیه‌ای محصولات را سریعاً درک کنند.\n\n'
        'بر اساس استاندارد سازمان غذا و دارو:\n'
        '• کم‌کالری: کمتر از ۴۰ کیلوکالری در ۱۰۰ گرم جامد\n'
        '• کم‌چربی: کمتر از ۳ گرم در ۱۰۰ گرم جامد\n'
        '• کم‌قند: کمتر از ۵ گرم در ۱۰۰ گرم جامد\n'
        '• کم‌نمک: کمتر از ۰.۳ گرم در ۱۰۰ گرم',
  );

  static const _stopLabels = IndicatorHelp(
    title: 'ویژگی‌های منفی (STOP)',
    description:
        'سیستم برچسب‌گذاری STOP به شناسایی غذاهای ناسالم کمک می‌کند.\n\n'
        'محصولات پرخطر:\n'
        '• کالری بالا: بیش از ۲۷۵ کیلوکالری در ۱۰۰ گرم جامد یا ۷۰ در ۱۰۰ میلی‌لیتر مایع\n'
        '• قند بالا: بیش از ۱۰ گرم در ۱۰۰ گرم جامد یا ۵ گرم در ۱۰۰ میلی‌لیتر مایع\n'
        '• سدیم بالا: بیش از ۱ گرم در ۱۰۰ گرم جامد یا ۰.۳ گرم در ۱۰۰ میلی‌لیتر مایع\n'
        '• حاوی چربی ترانس: اگر چربی ترانس بیشتر از ۰ باشد',
  );

  static const _calorieAnalysis = IndicatorHelp(
    title: 'تحلیل کالری',
    description:
        'در این بخش، درصد کالری حاصل از قند و چربی محصول محاسبه و نمایش داده می‌شود.\n\n'
        'درصد کالری از قند = (گرم قند × ۴ ÷ کالری) × ۱۰۰\n'
        'درصد کالری از چربی = (گرم چربی × ۹ ÷ کالری) × ۱۰۰\n\n'
        'این تحلیل به آگاهی بخشی در زمینه ارزش غذایی محصول کمک می‌کند.',
  );

  static const _default = IndicatorHelp(
    title: 'اطلاعات شاخص',
    description: 'توضیحات تکمیلی درباره شاخص‌های تغذیه‌ای',
  );

  static IndicatorHelp forLabel(String label) {
    final l = label.trim();
    if (l.contains('قند') && l.contains('درصد')) return _calorieFromSugar;
    if (l.contains('چربی') && l.contains('درصد')) return _calorieFromFat;
    if (l.contains('قند') || l.contains('شکر')) return _sugar;
    if (l.contains('ترانس') || l.contains('اسید چرب')) return _trans;
    if (l.contains('نمک') || l.contains('سدیم')) return _salt;
    if (l.contains('چربی')) return _fat;
    if (l.contains('کالری') || l.contains('انرژی')) return _calorie;
    return _default;
  }

  static IndicatorHelp forSection(IndicatorSection section) {
    switch (section) {
      case IndicatorSection.nutrientInfo:
        return const IndicatorHelp(
          title: 'اطلاعات تغذیه‌ای',
          description:
              'در این بخش، وضعیت هر شاخص تغذیه‌ای محصول بر اساس شاخص غذایی سازمان غذا و دارو (IFDA) نمایش داده می‌شود.\n\n'
              'برای هر شاخص، میزان محصول با حد مجاز مقایسه و وضعیت آن (سبز، زرد یا قرمز) مشخص می‌شود.\n\n'
              'برای اطلاعات بیشتر روی هر شاخص کلیک کنید.',
        );
      case IndicatorSection.positiveAttributes:
        return _nutrientClaims;
      case IndicatorSection.negativeAttributes:
        return _stopLabels;
      case IndicatorSection.calorieAnalysis:
        return _calorieAnalysis;
    }
  }
}

enum IndicatorSection {
  nutrientInfo,
  positiveAttributes,
  negativeAttributes,
  calorieAnalysis,
}
