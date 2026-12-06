import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../services/auth_http_client.dart';
import '../../services/auth_storage.dart';
import 'alternative_product.dart';

/// Thrown when [ProductDetailService.fetchByBarcode] receives HTTP 404.
class ProductNotFoundException implements Exception {
  final String barcode;
  ProductNotFoundException(this.barcode);

  @override
  String toString() => 'Product not found: $barcode';
}

/// One nutrient row from Nest `ifdaTrafficLights` (`green` | `orange` | `red` | `unknown`).
class IfdaNutrientLabelDto {
  final String level;
  final double? per100;
  final double? inPortion;

  const IfdaNutrientLabelDto({
    required this.level,
    this.per100,
    this.inPortion,
  });
}

/// Parsed `ifdaTrafficLights` on `GET /api/products/barcode/:barcode`.
class IfdaTrafficLightsDto {
  final String physicalType;
  final bool isHouseholdOil;
  final bool isMilkProduct;
  final IfdaNutrientLabelDto sugar;
  final IfdaNutrientLabelDto totalFat;
  final IfdaNutrientLabelDto salt;
  final IfdaNutrientLabelDto transFat;

  const IfdaTrafficLightsDto({
    required this.physicalType,
    required this.isHouseholdOil,
    required this.isMilkProduct,
    required this.sugar,
    required this.totalFat,
    required this.salt,
    required this.transFat,
  });

  factory IfdaTrafficLightsDto.fromJson(Map<String, dynamic> json) {
    IfdaNutrientLabelDto label(Map<String, dynamic>? m) {
      if (m == null) {
        return const IfdaNutrientLabelDto(level: 'unknown');
      }
      double? opt(dynamic v) {
        if (v == null) return null;
        if (v is num) return v.toDouble();
        return double.tryParse(v.toString());
      }

      return IfdaNutrientLabelDto(
        level: (m['level'] as String?) ?? 'unknown',
        per100: opt(m['per100']),
        inPortion: opt(m['inPortion']),
      );
    }

    return IfdaTrafficLightsDto(
      physicalType: (json['physicalType'] as String?) ?? 'solid',
      isHouseholdOil: json['isHouseholdOil'] as bool? ?? false,
      isMilkProduct: json['isMilkProduct'] as bool? ?? false,
      sugar: label(json['sugar'] as Map<String, dynamic>?),
      totalFat: label(json['totalFat'] as Map<String, dynamic>?),
      salt: label(json['salt'] as Map<String, dynamic>?),
      transFat: label(json['transFat'] as Map<String, dynamic>?),
    );
  }

}

class StopLabelsDto {
  final bool highCalories;
  final bool highSugar;
  final bool highSodium;
  final bool hasTransFat;
  final bool transFatFree;

  const StopLabelsDto({
    required this.highCalories,
    required this.highSugar,
    required this.highSodium,
    required this.hasTransFat,
    required this.transFatFree,
  });

  factory StopLabelsDto.fromJson(Map<String, dynamic> json) {
    bool v(dynamic x) => x as bool? ?? false;
    return StopLabelsDto(
      highCalories: v(json['highCalories']),
      highSugar: v(json['highSugar']),
      highSodium: v(json['highSodium']),
      hasTransFat: v(json['hasTransFat']),
      transFatFree: v(json['transFatFree']),
    );
  }
}

class NutrientClaimsDto {
  final String energy;
  final String fat;
  final String sugar;
  final String salt;

  const NutrientClaimsDto({
    required this.energy,
    required this.fat,
    required this.sugar,
    required this.salt,
  });

  factory NutrientClaimsDto.fromJson(Map<String, dynamic> json) {
    String v(dynamic x) => (x as String?) ?? 'none';
    return NutrientClaimsDto(
      energy: v(json['energy']),
      fat: v(json['fat']),
      sugar: v(json['sugar']),
      salt: v(json['salt']),
    );
  }
}

class ProductHeaderNumbersDto {
  final double? sugar;
  final double? totalFat;
  final double? salt;
  final double? transFat;
  final double? calorie;

  const ProductHeaderNumbersDto({
    this.sugar,
    this.totalFat,
    this.salt,
    this.transFat,
    this.calorie,
  });

  factory ProductHeaderNumbersDto.fromJson(Map<String, dynamic> json) {
    double? opt(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    return ProductHeaderNumbersDto(
      sugar: opt(json['sugar']),
      totalFat: opt(json['totalFat']),
      salt: opt(json['salt']),
      transFat: opt(json['transFat']),
      calorie: opt(json['calorie']),
    );
  }
}

/// Aggregate review info for a product (from `reviewSummary` on the product
/// detail response). `averageRating` is 0 when there are no reviews yet.
class ReviewSummary {
  final double averageRating;
  final int reviewCount;

  const ReviewSummary({
    required this.averageRating,
    required this.reviewCount,
  });

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    int toInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return ReviewSummary(
      averageRating: toDouble(json['averageRating']),
      reviewCount: toInt(json['reviewCount']),
    );
  }
}

class ProductDetailData {
  final int id;
  final String barcode;
  final String productName;
  final String? brand;
  final String? cluster;
  final String? childCluster;
  final String? pictureNew;
  final String? pictureOld;
  final double calorie;
  final double sugar;
  final double fat;
  final double salt;
  final double transFattyAcids;
  /// Serving size (g/ml) the raw nutrient values refer to.
  final double? per;
  final IfdaTrafficLightsDto? ifdaTrafficLights;
  final ProductHeaderNumbersDto? productHeaderNumbers;
  final NutrientClaimsDto? nutrientClaims;
  final StopLabelsDto? stopLabels;
  final ReviewSummary? reviewSummary;

  ProductDetailData({
    required this.id,
    required this.barcode,
    required this.productName,
    required this.brand,
    required this.cluster,
    this.childCluster,
    required this.pictureNew,
    required this.pictureOld,
    required this.calorie,
    required this.sugar,
    required this.fat,
    required this.salt,
    required this.transFattyAcids,
    this.per,
    this.ifdaTrafficLights,
    this.productHeaderNumbers,
    this.nutrientClaims,
    this.stopLabels,
    this.reviewSummary,
  });

  factory ProductDetailData.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    double toDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    IfdaTrafficLightsDto? ifda;
    final rawIfda = json['ifdaTrafficLights'];
    if (rawIfda is Map<String, dynamic>) {
      ifda = IfdaTrafficLightsDto.fromJson(rawIfda);
    }

    NutrientClaimsDto? claims;
    final rawClaims = json['nutrientClaims'];
    if (rawClaims is Map<String, dynamic>) {
      claims = NutrientClaimsDto.fromJson(rawClaims);
    }
    StopLabelsDto? stop;
    final rawStop = json['stopLabels'];
    if (rawStop is Map<String, dynamic>) {
      stop = StopLabelsDto.fromJson(rawStop);
    }

    ProductHeaderNumbersDto? headerNumbers;
    final rawHeader = json['productHeaderNumbers'];
    if (rawHeader is Map<String, dynamic>) {
      headerNumbers = ProductHeaderNumbersDto.fromJson(rawHeader);
    }

    ReviewSummary? reviewSummary;
    final rawReviewSummary = json['reviewSummary'];
    if (rawReviewSummary is Map<String, dynamic>) {
      reviewSummary = ReviewSummary.fromJson(rawReviewSummary);
    }

    return ProductDetailData(
      id: toInt(json['id']),
      barcode: (json['barcode'] as String?) ?? '',
      productName: (json['productName'] as String?) ?? '',
      brand: json['brand'] as String?,
      cluster: json['cluster'] as String?,
      childCluster: json['childCluster'] as String?,
      pictureNew: json['pictureNew'] as String?,
      pictureOld: json['pictureOld'] as String?,
      calorie: toDouble(json['calorie']),
      sugar: toDouble(json['sugar']),
      fat: toDouble(json['fat']),
      salt: toDouble(json['salt']),
      transFattyAcids: toDouble(json['transfattyAcids']),
      per: toDouble(json['per']) > 0 ? toDouble(json['per']) : null,
      ifdaTrafficLights: ifda,
      productHeaderNumbers: headerNumbers,
      nutrientClaims: claims,
      stopLabels: stop,
      reviewSummary: reviewSummary,
    );
  }
}

class ProductDetailService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  static Future<ProductDetailData> fetchByBarcode(String barcode) async {
    final response = await authGet(
      Uri.parse('$baseUrl/products/barcode/$barcode'),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode == 404) {
      throw ProductNotFoundException(barcode);
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch product details (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return ProductDetailData.fromJson(body);
  }

  static Future<AlternativeProductsResult> fetchAlternativesByBarcode(
    String barcode, {
    int limit = 10,
  }) async {
    final response = await authGet(
      Uri.parse('$baseUrl/products/barcode/$barcode/alternatives?limit=$limit'),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch alternatives (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      final list = decoded['alternatives'] as List<dynamic>? ?? const [];
      return AlternativeProductsResult(
        personalized: decoded['personalized'] as bool? ?? false,
        rankingProfileLabel: decoded['rankingProfileLabel'] as String?,
        products: list
            .whereType<Map<String, dynamic>>()
            .map(_toAlternativeProduct)
            .toList(),
      );
    }

    if (decoded is List<dynamic>) {
      return AlternativeProductsResult(
        products: decoded
            .whereType<Map<String, dynamic>>()
            .map(_toAlternativeProduct)
            .toList(),
      );
    }

    return const AlternativeProductsResult(products: []);
  }

  static Future<void> addConsumedProduct({
    required int userId,
    required int productId,
    required double quantity,
    required String mealType,
    double? servingSize,
    String? unit,
  }) async {
    final response = await authPost(
      Uri.parse('$baseUrl/nutrition/consumed'),
      body: jsonEncode({
        'userId': userId,
        'productId': productId,
        'quantity': quantity,
        if (servingSize != null) 'servingSize': servingSize,
        if (unit != null) 'unit': unit,
        'mealType': mealType,
      }),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception(
        'Failed to add consumed product (${response.statusCode}): ${response.body}',
      );
    }
  }

  /// Fetches consulting advice text for a given child cluster.
  /// Returns null when no advice is available (HTTP 404).
  static Future<String?> fetchClusterAdvice(String childCluster) async {
    final encoded = Uri.encodeComponent(childCluster);
    final response = await authGet(
      Uri.parse('$baseUrl/products/clusters/advice/$encoded'),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode == 404) {
      return null;
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch cluster advice (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['advice'] as String?) ?? '';
  }

  /// Submits a product review. Returns the updated [ReviewSummary].
  static Future<ReviewSummary> submitReview({
    required String barcode,
    required int packaging,
    required int valueForPrice,
    required int taste,
    required int printQuality,
    String? comment,
  }) async {
    final response = await authPost(
      Uri.parse('$baseUrl/products/barcode/$barcode/reviews'),
      body: jsonEncode({
        'packaging': packaging,
        'valueForPrice': valueForPrice,
        'taste': taste,
        'printQuality': printQuality,
        if (comment != null && comment.trim().isNotEmpty) 'comment': comment,
      }),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to submit review (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final summary = body['reviewSummary'] as Map<String, dynamic>?;
    if (summary != null) {
      return ReviewSummary.fromJson(summary);
    }
    // Fallback: re-fetch the product to get the summary.
    final product = await fetchByBarcode(barcode);
    return product.reviewSummary ??
        const ReviewSummary(averageRating: 0, reviewCount: 0);
  }

  /// Asks the AI consultant a question about the product identified by
  /// [barcode]. [history] carries prior turns (role + content) so the model
  /// can keep conversational context. Returns the assistant reply text.
  static Future<String> productConsult({
    required String barcode,
    required String message,
    List<Map<String, String>> history = const [],
  }) async {
    final response = await authPost(
      Uri.parse('$baseUrl/ai/product-consult/$barcode'),
      body: jsonEncode({
        'message': message,
        if (history.isNotEmpty)
          'history': history
              .map((h) => {'role': h['role'], 'content': h['content']})
              .toList(),
      }),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode == 503) {
      throw Exception('سرویس مشاوره هوشمند در حال حاضر در دسترس نیست.');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to get AI consult (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['reply'] as String?) ?? '';
  }

  /// General nutrition chat (not scoped to a product). Grounded in the
  /// user's profile + recent 7-day consumption on the backend.
  static Future<String> nutritionChat({
    required String message,
    List<Map<String, String>> history = const [],
  }) async {
    final response = await authPost(
      Uri.parse('$baseUrl/ai/nutrition-chat'),
      body: jsonEncode({
        'message': message,
        if (history.isNotEmpty)
          'history': history
              .map((h) => {'role': h['role'], 'content': h['content']})
              .toList(),
      }),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode == 503) {
      throw Exception('سرویس مشاوره هوشمند در حال حاضر در دسترس نیست.');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to get AI consult (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['reply'] as String?) ?? '';
  }

  /// One-shot explanation of why [alternativeBarcode] is healthier than
  /// [consumedBarcode].
  static Future<String> explainAlternative({
    required String consumedBarcode,
    required String alternativeBarcode,
  }) async {
    final response = await authPost(
      Uri.parse('$baseUrl/ai/explain-alternative'),
      body: jsonEncode({
        'consumedBarcode': consumedBarcode,
        'alternativeBarcode': alternativeBarcode,
      }),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode == 503) {
      throw Exception('سرویس مشاوره هوشمند در حال حاضر در دسترس نیست.');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to get AI explanation (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['reply'] as String?) ?? '';
  }

  /// One-shot personalized explanation + advice for an active health warning.
  static Future<String> explainWarning({
    required String title,
    required String description,
    List<Map<String, String?>> relatedProducts = const [],
  }) async {
    final response = await authPost(
      Uri.parse('$baseUrl/ai/explain-warning'),
      body: jsonEncode({
        'title': title,
        'description': description,
        if (relatedProducts.isNotEmpty)
          'relatedProducts': relatedProducts,
      }),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode == 503) {
      throw Exception('سرویس مشاوره هوشمند در حال حاضر در دسترس نیست.');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to get AI explanation (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['reply'] as String?) ?? '';
  }


  static AlternativeProduct _toAlternativeProduct(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0;
    }

    double? toOptionalDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    AlternativeNutrientInfo nutrientFromIfda(
      Map<String, dynamic>? ifda,
      double fallbackPer100,
    ) {
      if (ifda == null) {
        return AlternativeNutrientInfo(per100: fallbackPer100);
      }
      return AlternativeNutrientInfo(
        per100: toOptionalDouble(ifda['per100']) ?? fallbackPer100,
        level: (ifda['level'] as String?) ?? 'unknown',
      );
    }

    final ifdaRoot = json['ifdaTrafficLights'] as Map<String, dynamic>?;
    final header = json['productHeaderNumbers'] as Map<String, dynamic>?;

    final calorie = toDouble(json['calorie']);
    final per = toDouble(json['per']);
    final caloriePer100 =
        toOptionalDouble(header?['calorie']) ??
        (per > 0 ? (calorie / per) * 100 : null);

    String fmt(num v, String unit) {
      return '${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)} $unit';
    }

    return AlternativeProduct(
      barcode: (json['barcode'] as String?) ?? '',
      imageUrl:
          (json['pictureNew'] as String?) ?? (json['pictureOld'] as String?),
      name: (json['productName'] as String?) ?? 'محصول',
      brand: json['brand'] as String?,
      calories: fmt(calorie, 'کالری'),
      weight: per > 0 ? fmt(per, 'گرم') : '100 گرم',
      caloriePer100: caloriePer100,
      fat: nutrientFromIfda(
        ifdaRoot?['totalFat'] as Map<String, dynamic>?,
        toDouble(header?['totalFat'] ?? json['fat']),
      ),
      salt: nutrientFromIfda(
        ifdaRoot?['salt'] as Map<String, dynamic>?,
        toDouble(header?['salt'] ?? json['salt']),
      ),
      sugar: nutrientFromIfda(
        ifdaRoot?['sugar'] as Map<String, dynamic>?,
        toDouble(header?['sugar'] ?? json['sugar']),
      ),
      transFat: nutrientFromIfda(
        ifdaRoot?['transFat'] as Map<String, dynamic>?,
        toDouble(header?['transFat'] ?? json['transfattyAcids']),
      ),
      reasons: ((json['reasons'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }
}
