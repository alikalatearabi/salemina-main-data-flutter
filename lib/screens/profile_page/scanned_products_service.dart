import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../services/auth_http_client.dart';
import '../../services/auth_storage.dart';

class ScannedProductConsumption {
  final int id;
  final double? servingSize;
  final String? unit;
  final String mealType;
  final DateTime consumedAt;
  final double calories;

  const ScannedProductConsumption({
    required this.id,
    this.servingSize,
    this.unit,
    required this.mealType,
    required this.consumedAt,
    required this.calories,
  });

  factory ScannedProductConsumption.fromJson(Map<String, dynamic> json) {
    double? toDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return ScannedProductConsumption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      servingSize: toDouble(json['servingSize']),
      unit: json['unit'] as String?,
      mealType: (json['mealType'] as String?) ?? 'SNACK',
      consumedAt: DateTime.tryParse((json['consumedAt'] as String?) ?? '') ??
          DateTime.now(),
      calories: toDouble(json['calories']) ?? 0,
    );
  }
}

class ScannedProductHistoryItem {
  final int productId;
  final String barcode;
  final String productName;
  final String? brand;
  final String? pictureNew;
  final String? pictureOld;
  final DateTime? lastViewedAt;
  final int viewCount;
  final List<ScannedProductConsumption> consumptions;

  const ScannedProductHistoryItem({
    required this.productId,
    required this.barcode,
    required this.productName,
    this.brand,
    this.pictureNew,
    this.pictureOld,
    this.lastViewedAt,
    required this.viewCount,
    required this.consumptions,
  });

  bool get wasConsumed => consumptions.isNotEmpty;

  factory ScannedProductHistoryItem.fromJson(Map<String, dynamic> json) {
    final rawConsumptions = json['consumptions'] as List<dynamic>? ?? const [];
    return ScannedProductHistoryItem(
      productId: (json['productId'] as num?)?.toInt() ?? 0,
      barcode: (json['barcode'] as String?) ?? '',
      productName: (json['productName'] as String?) ?? 'محصول',
      brand: json['brand'] as String?,
      pictureNew: json['pictureNew'] as String?,
      pictureOld: json['pictureOld'] as String?,
      lastViewedAt: json['lastViewedAt'] != null
          ? DateTime.tryParse(json['lastViewedAt'] as String)
          : null,
      viewCount: (json['viewCount'] as num?)?.toInt() ?? 0,
      consumptions: rawConsumptions
          .map((e) =>
              ScannedProductConsumption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ScannedProductsService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  static Future<List<ScannedProductHistoryItem>> fetchHistory() async {
    final response =
        await authGet(Uri.parse('$baseUrl/users/me/scanned-products'));

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load scanned products (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items = body['items'] as List<dynamic>? ?? const [];
    return items
        .map((e) =>
            ScannedProductHistoryItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> recordProductView({
    required int productId,
    String source = 'browse',
  }) async {
    final response = await authPost(
      Uri.parse('$baseUrl/users/me/product-views'),
      body: jsonEncode({
        'productId': productId,
        'source': source,
      }),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      return;
    }
    if (response.statusCode != 201 && response.statusCode != 200) {
      return;
    }
  }
}
