import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../services/auth_http_client.dart';
import '../../../services/auth_storage.dart';

class ConsumedHistoryItem {
  final int id;
  final int productId;
  final String barcode;
  final String productName;
  final String? brand;
  final String? pictureNew;
  final String? pictureOld;
  final double quantity;
  final double? servingSize;
  final String? unit;
  final String mealType;
  final DateTime consumedAt;
  final double calories;
  final double sugar;
  final double fat;
  final double salt;
  final double transFat;

  const ConsumedHistoryItem({
    required this.id,
    required this.productId,
    required this.barcode,
    required this.productName,
    this.brand,
    this.pictureNew,
    this.pictureOld,
    required this.quantity,
    this.servingSize,
    this.unit,
    required this.mealType,
    required this.consumedAt,
    required this.calories,
    required this.sugar,
    required this.fat,
    required this.salt,
    this.transFat = 0,
  });

  String get imageUrl {
    final neu = pictureNew?.trim();
    if (neu != null && neu.isNotEmpty) return neu;
    return pictureOld?.trim() ?? '';
  }

  String get mealLabel {
    switch (mealType) {
      case 'BREAKFAST':
        return 'صبحانه';
      case 'LUNCH':
        return 'ناهار';
      case 'DINNER':
        return 'شام';
      case 'SNACK':
        return 'میان‌وعده';
      default:
        return mealType;
    }
  }

  String get amountLabel {
    var size = servingSize;
    final raw = unit?.trim().toLowerCase() ?? '';
    final u = switch (raw) {
      '' || 'g' => 'گرم',
      'ml' => 'میلی‌لیتر',
      'tbsp' => 'قاشق غذاخوری',
      _ => unit!.trim(),
    };
    // The server stores tablespoons as grams (x15), keeping the unit name.
    if (raw == 'tbsp' && size != null) size = size / 15;
    if (size != null && size > 0) {
      final text = size % 1 == 0
          ? size.toInt().toString()
          : size.toStringAsFixed(1);
      return '$text $u';
    }
    final q = quantity % 1 == 0
        ? quantity.toInt().toString()
        : quantity.toStringAsFixed(1);
    return '$q واحد';
  }

  factory ConsumedHistoryItem.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v, [double fallback = 0]) {
      if (v == null) return fallback;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? fallback;
    }

    final nutrients =
        json['nutritionalValues'] as Map<String, dynamic>? ?? const {};

    return ConsumedHistoryItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      productId: (json['productId'] as num?)?.toInt() ?? 0,
      barcode: (json['barcode'] as String?) ?? '',
      productName: (json['productName'] as String?) ?? 'محصول',
      brand: json['brand'] as String?,
      pictureNew: json['pictureNew'] as String?,
      pictureOld: json['pictureOld'] as String?,
      quantity: toDouble(json['quantity'], 1),
      servingSize: json['servingSize'] == null
          ? null
          : toDouble(json['servingSize']),
      unit: json['unit'] as String?,
      mealType: (json['mealType'] as String?) ?? 'SNACK',
      consumedAt: DateTime.tryParse((json['consumedAt'] as String?) ?? '') ??
          DateTime.now(),
      calories: toDouble(nutrients['calories']),
      sugar: toDouble(nutrients['sugar']),
      fat: toDouble(nutrients['fat']),
      salt: toDouble(nutrients['salt']),
      transFat: toDouble(nutrients['transFat']),
    );
  }
}

class ConsumptionHistoryService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  static Future<int> _requireUserId() async {
    final userId = await AuthStorage.getUserId();
    if (userId == null) {
      throw Exception('No userId found. Please sign in again.');
    }
    return userId;
  }

  /// Fetches the user's consumed products, newest first.
  static Future<List<ConsumedHistoryItem>> fetchConsumed({
    DateTime? startDate,
    DateTime? endDate,
    String? mealType,
    int limit = 50,
  }) async {
    final userId = await _requireUserId();
    final params = <String>['limit=$limit'];
    if (startDate != null) {
      params.add('startDate=${startDate.toIso8601String().split('T').first}');
    }
    if (endDate != null) {
      params.add('endDate=${endDate.toIso8601String().split('T').first}');
    }
    if (mealType != null && mealType.isNotEmpty) {
      params.add('mealType=$mealType');
    }

    final response = await authGet(
      Uri.parse(
        '$baseUrl/nutrition/consumed/user/$userId?${params.join('&')}',
      ),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load consumption history (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body);
    List<dynamic> items;
    if (body is Map<String, dynamic>) {
      items = body['items'] as List<dynamic>? ?? const [];
    } else if (body is List<dynamic>) {
      items = body;
    } else {
      items = const [];
    }

    return items
        .whereType<Map<String, dynamic>>()
        .map(ConsumedHistoryItem.fromJson)
        .toList();
  }
}
