enum RiskTagLevel { high, medium, low }

class RelatedProduct {
  final String name;
  final String imageUrl;
  final String calories;
  final String sugar;
  final String salt;
  final String fat;

  RelatedProduct({
    required this.name,
    required this.imageUrl,
    required this.calories,
    required this.sugar,
    required this.salt,
    required this.fat,
  });

  factory RelatedProduct.fromJson(Map<String, dynamic> json) {
    return RelatedProduct(
      name: (json['name'] as String?) ?? '',
      imageUrl: (json['imageUrl'] as String?) ?? '',
      calories: (json['calories']?.toString()) ?? '0',
      sugar: (json['sugar']?.toString()) ?? '0',
      salt: (json['salt']?.toString()) ?? '0',
      fat: (json['fat']?.toString()) ?? '0',
    );
  }
}

/// Counts of last-7-day traffic-light bands for a nutrient warning.
class WeekDayBands {
  final int green;
  final int orange;
  final int red;
  final int empty;

  const WeekDayBands({
    this.green = 0,
    this.orange = 0,
    this.red = 0,
    this.empty = 0,
  });

  bool get hasAny => green + orange + red + empty > 0;

  factory WeekDayBands.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const WeekDayBands();
    int n(dynamic v) => (v as num?)?.toInt() ?? 0;
    return WeekDayBands(
      green: n(json['green']),
      orange: n(json['orange']),
      red: n(json['red']),
      empty: n(json['empty']),
    );
  }
}

class HealthWarning {
  final int id;
  final String title;
  final String fullDescription;
  final RiskTagLevel riskTagLevel;
  /// `near` = approaching daily limit; `over` = exceeded; null = unknown/legacy.
  final String? band;
  final WeekDayBands? weekBands;
  final List<RelatedProduct> relatedProducts;

  HealthWarning({
    required this.id,
    required this.title,
    required this.fullDescription,
    required this.riskTagLevel,
    this.band,
    this.weekBands,
    required this.relatedProducts,
  });

  factory HealthWarning.fromJson(Map<String, dynamic> json) {
    final level = (json['riskLevel'] as String?) ?? 'medium';
    RiskTagLevel parsed;
    switch (level) {
      case 'high':
        parsed = RiskTagLevel.high;
        break;
      case 'low':
        parsed = RiskTagLevel.low;
        break;
      default:
        parsed = RiskTagLevel.medium;
    }
    final products = (json['relatedProducts'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(RelatedProduct.fromJson)
        .toList();
    final weekRaw = json['weekBands'];
    return HealthWarning(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      fullDescription: (json['description'] as String?) ?? '',
      riskTagLevel: parsed,
      band: json['band'] as String?,
      weekBands: weekRaw is Map<String, dynamic>
          ? WeekDayBands.fromJson(weekRaw)
          : null,
      relatedProducts: products,
    );
  }
}
