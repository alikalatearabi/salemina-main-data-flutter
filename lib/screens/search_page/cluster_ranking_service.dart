import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../services/auth_http_client.dart';
import '../../services/auth_session.dart';
import '../../utility/english_to_persian_number.dart';

class ChildClusterSummary {
  final String childCluster;
  final int productCount;

  ChildClusterSummary({
    required this.childCluster,
    required this.productCount,
  });

  factory ChildClusterSummary.fromJson(Map<String, dynamic> json) {
    return ChildClusterSummary(
      childCluster: (json['childCluster'] as String?) ?? '',
      productCount: (json['productCount'] as num?)?.toInt() ?? 0,
    );
  }

  String countLabel() {
    return toPersianNumber(productCount.toString());
  }
}

class ClusterSummary {
  final String cluster;
  final int productCount;
  final List<ChildClusterSummary> childClusters;

  ClusterSummary({
    required this.cluster,
    required this.productCount,
    this.childClusters = const [],
  });

  factory ClusterSummary.fromJson(Map<String, dynamic> json) {
    final children = (json['childClusters'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ChildClusterSummary.fromJson)
        .where((c) => c.childCluster.isNotEmpty)
        .toList();
    return ClusterSummary(
      cluster: (json['cluster'] as String?) ?? '',
      productCount: (json['productCount'] as num?)?.toInt() ?? 0,
      childClusters: children,
    );
  }

  String countLabel() {
    return '${toPersianNumber(productCount.toString())} محصول';
  }
}

class RankedProduct {
  final String barcode;
  final String productName;
  final String? brand;
  final String? pictureNew;
  final String? pictureOld;
  final double? per;
  final double? calorie;
  final double? sugar;
  final double? fat;
  final double? salt;
  final double? transFattyAcids;

  RankedProduct({
    required this.barcode,
    required this.productName,
    this.brand,
    this.pictureNew,
    this.pictureOld,
    this.per,
    this.calorie,
    this.sugar,
    this.fat,
    this.salt,
    this.transFattyAcids,
  });

  factory RankedProduct.fromJson(Map<String, dynamic> json) {
    double? toDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return RankedProduct(
      barcode: (json['barcode'] as String?) ?? '',
      productName: (json['productName'] as String?) ?? '',
      brand: json['brand'] as String?,
      pictureNew: json['pictureNew'] as String?,
      pictureOld: json['pictureOld'] as String?,
      per: toDouble(json['per']),
      calorie: toDouble(json['calorie']),
      sugar: toDouble(json['sugar']),
      fat: toDouble(json['fat']),
      salt: toDouble(json['salt']),
      transFattyAcids: toDouble(json['transfattyAcids']),
    );
  }

  double? _per100(double? value) {
    if (value == null) return null;
    if (per == null || per! <= 0) return value;
    return value * 100 / per!;
  }

  String servingLabel() {
    return '${toPersianNumber('100')} گرم';
  }

  String valueForIndicator(String indicator) {
    double? v;
    switch (indicator) {
      case 'قند':
        v = _per100(sugar);
        break;
      case 'چربی':
        v = _per100(fat);
        break;
      case 'اسید چرب':
        v = _per100(transFattyAcids);
        break;
      case 'نمک':
        v = _per100(salt);
        break;
      default:
        v = _per100(calorie);
    }
    if (v == null) return '—';
    final formatted =
        v.abs() >= 10 || v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
    return toPersianNumber(formatted);
  }
}

class ClusterRankingService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  static Future<List<ClusterSummary>> fetchClusters() async {
    final treeResponse = await authGet(Uri.parse('$baseUrl/products/clusters/tree'));
    await throwIfUnauthorized(treeResponse.statusCode);
    if (treeResponse.statusCode == 200) {
      final data = jsonDecode(treeResponse.body) as List<dynamic>;
      return data
          .map((e) => ClusterSummary.fromJson(e as Map<String, dynamic>))
          .where((c) => c.cluster.isNotEmpty)
          .toList();
    }

    final response = await authGet(Uri.parse('$baseUrl/products/clusters'));
    await throwIfUnauthorized(response.statusCode);
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load clusters (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((e) => ClusterSummary.fromJson(e as Map<String, dynamic>))
        .where((c) => c.cluster.isNotEmpty)
        .toList();
  }

  static Future<List<RankedProduct>> fetchRankedProducts({
    required String cluster,
    String? childCluster,
    required String sortBy,
    int limit = 100,
  }) async {
    final params = <String, String>{
      'cluster': cluster,
      'sortBy': sortBy,
      'sortOrder': 'asc',
      'limit': limit.toString(),
    };
    if (childCluster != null && childCluster.isNotEmpty) {
      params['childCluster'] = childCluster;
    }

    final uri = Uri.parse('$baseUrl/products').replace(queryParameters: params);
    final response = await authGet(uri);

    await throwIfUnauthorized(response.statusCode);
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load ranked products (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((e) => RankedProduct.fromJson(e as Map<String, dynamic>))
        .where((p) => p.barcode.isNotEmpty)
        .toList();
  }

  /// Maps [SortButton] index to API `sortBy` value.
  static String sortByFromIndex(int index) {
    switch (index) {
      case 1:
        return 'calorie';
      case 2:
        return 'sugar';
      case 3:
        return 'fat';
      case 4:
        return 'transfattyAcids';
      case 5:
        return 'salt';
      case 6:
        return 'personalized';
      case 0:
      default:
        return 'healthiest';
    }
  }

  static String indicatorFromSortIndex(int index) {
    switch (index) {
      case 2:
        return 'قند';
      case 3:
        return 'چربی';
      case 4:
        return 'اسید چرب';
      case 5:
        return 'نمک';
      default:
        return 'کالری';
    }
  }
}
