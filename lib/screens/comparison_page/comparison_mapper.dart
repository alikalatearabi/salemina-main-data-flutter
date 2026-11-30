import '../product_page/product_detail_service.dart';

String toPersianDigits(String input) {
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '.'];
  const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹', '٫'];
  var result = input;
  for (var i = 0; i < english.length; i++) {
    result = result.replaceAll(english[i], persian[i]);
  }
  return result;
}

String _formatNum(double value) {
  final text = value % 1 == 0
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
  return toPersianDigits(text);
}

String _formatGram(double value) => '${_formatNum(value)} گ';

String _formatCal(double value) => '${_formatNum(value)}کال';

String? _claimLabel(String claim) {
  switch (claim) {
    case 'free_calorie':
      return 'بدون کالری';
    case 'low_calorie':
      return 'کم کالری';
    case 'free_fat':
      return 'بدون چربی';
    case 'low_fat':
      return 'کم چربی';
    case 'free_sugar':
      return 'بدون قند';
    case 'low_sugar':
      return 'کم قند';
    case 'free_salt':
      return 'بدون نمک';
    case 'very_low_salt':
      return 'بسیار کم نمک';
    case 'low_salt':
      return 'کم نمک';
    default:
      return null;
  }
}

String _formatIfda(IfdaNutrientLabelDto label) {
  if (label.per100 == null) return '-';
  final value = _formatNum(label.per100!);
  if (label.level == 'green') {
    return 'کمتر $valueگ';
  }
  return '$value گ';
}

String _formatClaimValue(String claim, double rawValue, String unit) {
  final label = _claimLabel(claim);
  if (label == null) return '-';
  final valueText = unit == 'کال'
      ? '${_formatNum(rawValue)}$unit'
      : '${_formatNum(rawValue)} $unit';
  return '$label ($valueText)';
}

String _formatStopValue(bool flagged, String formattedValue) {
  return flagged ? formattedValue : '-';
}

/// Maps [ProductDetailData] into the row keys used by [ComparisonScreen].
Map<String, dynamic> comparisonMapFromProduct(ProductDetailData product) {
  final ifda = product.ifdaTrafficLights;
  final claims = product.nutrientClaims;
  final stop = product.stopLabels;

  final sugarCalories = product.sugar * 4;
  final fatCalories = product.fat * 9;

  return {
    'barcode': product.barcode,
    'name': product.productName,
    'brand': product.brand ?? '',
    'imageUrl': product.pictureNew ?? product.pictureOld,
    'calories': _formatNum(product.calorie),
    'fat': _formatGram(product.fat),
    'saturatedFat': _formatGram(product.transFattyAcids),
    'sugar': _formatGram(product.sugar),
    'salt': _formatGram(product.salt),
    'fnd_sugar': ifda != null ? _formatIfda(ifda.sugar) : '-',
    'fnd_totalFat': ifda != null ? _formatIfda(ifda.totalFat) : '-',
    'fnd_salt': ifda != null ? _formatIfda(ifda.salt) : '-',
    'fnd_transFat': ifda != null ? _formatIfda(ifda.transFat) : '-',
    'nutrient_claim_energy': claims != null
        ? _formatClaimValue(claims.energy, product.calorie, 'کال')
        : '-',
    'nutrient_claim_fat': claims != null
        ? _formatClaimValue(claims.fat, product.fat, 'گ')
        : '-',
    'nutrient_claim_sugar': claims != null
        ? _formatClaimValue(claims.sugar, product.sugar, 'گ')
        : '-',
    'nutrient_claim_salt': claims != null
        ? _formatClaimValue(claims.salt, product.salt, 'گ')
        : '-',
    'nutrient_claim_trans': stop != null && stop.transFatFree
        ? 'بدون چربی ترانس (${_formatGram(product.transFattyAcids)})'
        : '-',
    'stop_energy': stop != null
        ? _formatStopValue(stop.highCalories, _formatCal(product.calorie))
        : '-',
    'stop_sugar': stop != null
        ? _formatStopValue(stop.highSugar, _formatGram(product.sugar))
        : '-',
    'stop_salt': stop != null
        ? _formatStopValue(stop.highSodium, _formatGram(product.salt))
        : '-',
    'stop_trans_fat': stop != null
        ? _formatStopValue(
            stop.hasTransFat,
            _formatGram(product.transFattyAcids),
          )
        : '-',
    'analysis_total_calories': _formatCal(product.calorie),
    'analysis_sugar_calories': _formatCal(sugarCalories),
    'analysis_fat_calories': _formatCal(fatCalories),
  };
}
