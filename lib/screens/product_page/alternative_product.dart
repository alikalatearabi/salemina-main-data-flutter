import 'package:flutter/material.dart';

class AlternativeNutrientInfo {
  final double? per100;
  final String level;

  const AlternativeNutrientInfo({
    this.per100,
    this.level = 'unknown',
  });

  Color get color {
    switch (level) {
      case 'green':
        return const Color(0xFF25A749);
      case 'orange':
        return const Color(0xFFAE701E);
      case 'red':
        return const Color(0xFFD44661);
      default:
        return const Color(0xFF657381);
    }
  }

  String get formattedValue {
    if (per100 == null) return '-';
    final v = per100!;
    final text = v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    return '$text گرم';
  }
}

class AlternativeProduct {
  final String barcode;
  final String? imageUrl;
  final String name;
  final String? brand;
  final String calories;
  final String weight;
  final double? caloriePer100;
  final AlternativeNutrientInfo fat;
  final AlternativeNutrientInfo salt;
  final AlternativeNutrientInfo sugar;
  final AlternativeNutrientInfo transFat;
  final List<String> reasons;

  AlternativeProduct({
    required this.barcode,
    this.imageUrl,
    required this.name,
    this.brand,
    required this.calories,
    required this.weight,
    this.caloriePer100,
    required this.fat,
    required this.salt,
    required this.sugar,
    required this.transFat,
    this.reasons = const [],
  });
}

class AlternativeProductsResult {
  final bool personalized;
  final String? rankingProfileLabel;
  final List<AlternativeProduct> products;

  const AlternativeProductsResult({
    this.personalized = false,
    this.rankingProfileLabel,
    this.products = const [],
  });
}
