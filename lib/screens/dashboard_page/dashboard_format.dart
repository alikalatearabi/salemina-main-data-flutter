import '../../utility/english_to_persian_number.dart';

enum DashboardPeriodLimit {
  daily,
  weekly,
  monthly,
  yearly,
}

int daysInMonth(int year, int month) {
  return DateTime(year, month + 1, 0).day;
}

int daysInYear(int year) {
  return DateTime(year, 2, 29).month == 2 && DateTime(year, 3, 0).day == 29
      ? 366
      : 365;
}

/// Scales a personalized daily limit to the dashboard period total.
double periodRecommendedLimit(
  double dailyLimit,
  DashboardPeriodLimit period, {
  int? year,
  int? month,
}) {
  if (dailyLimit <= 0) return dailyLimit;

  final now = DateTime.now();
  final targetYear = year ?? now.year;
  final targetMonth = month ?? now.month;

  switch (period) {
    case DashboardPeriodLimit.daily:
      return dailyLimit;
    case DashboardPeriodLimit.weekly:
      return dailyLimit * 7;
    case DashboardPeriodLimit.monthly:
      return dailyLimit * daysInMonth(targetYear, targetMonth);
    case DashboardPeriodLimit.yearly:
      return dailyLimit * daysInYear(targetYear);
  }
}

/// Sum of chart values for the active period (day / week / month / year).
double periodConsumedTotal(List<double> values) {
  return values.fold(0.0, (sum, value) => sum + value);
}

/// Recommended limit shown on each chart point in the details screen.
List<double> periodPointRecommendedLimits({
  required double dailyLimit,
  required DashboardPeriodLimit period,
  required int pointCount,
  int? year,
}) {
  if (pointCount <= 0) return const [];

  final targetYear = year ?? DateTime.now().year;

  switch (period) {
    case DashboardPeriodLimit.daily:
      return List<double>.filled(pointCount, dailyLimit);
    case DashboardPeriodLimit.weekly:
      return List<double>.filled(pointCount, dailyLimit);
    case DashboardPeriodLimit.monthly:
      return List<double>.filled(pointCount, dailyLimit * 7);
    case DashboardPeriodLimit.yearly:
      return List.generate(
        pointCount,
        (index) => dailyLimit * daysInMonth(targetYear, index + 1),
      );
  }
}

String formatDashboardAmount(double value, {int fractionDigits = 2}) {
  final text = value % 1 == 0
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(fractionDigits);
  return toPersianNumber(text);
}

String formatDashboardPercent(double value, {int fractionDigits = 2}) {
  return '${formatDashboardAmount(value, fractionDigits: fractionDigits)}٪';
}

String remainingLimitCaption(double remaining, String unitLabel) {
  if (remaining >= 0) {
    return 'باقی‌مانده حد مجاز ${formatDashboardAmount(remaining)} $unitLabel';
  }
  return '${formatDashboardAmount(-remaining)} $unitLabel بیش از حد مجاز';
}

String allowedLimitCaption(double limit, String unitLabel) {
  return 'حد مجاز ${formatDashboardAmount(limit)} $unitLabel';
}

String formatDashboardDayLabel(int day) {
  return toPersianNumber(day.toString());
}

String unitLabelForMetricTitle(String title) {
  switch (title) {
    case 'کالری':
      return 'کیلوکالری';
    default:
      return 'گرم';
  }
}
