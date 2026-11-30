class BmiCalculator {
  static const double healthyMin = 18.5;
  static const double healthyMax = 24.9;
  static const double suggested = 22.0;

  static double value(double weightKg, int heightCm) {
    final heightM = heightCm / 100.0;
    if (heightM <= 0 || weightKg <= 0) return 0;
    return weightKg / (heightM * heightM);
  }

  static double weightFor(double bmi, int heightCm) {
    final heightM = heightCm / 100.0;
    return bmi * heightM * heightM;
  }

  static bool isHealthy(double bmi) =>
      bmi >= healthyMin && bmi <= healthyMax;

  static String categoryFa(double bmi) {
    if (bmi <= 0) return 'نامشخص';
    if (bmi < healthyMin) return 'کمبود وزن';
    if (bmi <= healthyMax) return 'وزن سالم';
    if (bmi < 30) return 'اضافه وزن';
    return 'چاقی';
  }
}
