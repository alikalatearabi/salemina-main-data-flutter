import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../services/auth_http_client.dart';
import '../../services/auth_session.dart';

class ProductSearchFacet {
  final String cluster;
  final int count;

  const ProductSearchFacet({
    required this.cluster,
    required this.count,
  });

  factory ProductSearchFacet.fromJson(Map<String, dynamic> json) {
    return ProductSearchFacet(
      cluster: (json['cluster'] as String?) ?? 'سایر',
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class ProductSearchItem {
  final int id;
  final String barcode;
  final String productName;
  final String? brand;
  final String? cluster;
  final String? childCluster;
  final String? pictureNew;
  final String? pictureOld;

  ProductSearchItem({
    required this.id,
    required this.barcode,
    required this.productName,
    required this.brand,
    required this.cluster,
    required this.childCluster,
    required this.pictureNew,
    required this.pictureOld,
  });

  String get clusterLabel {
    final parent = cluster?.trim();
    final child = childCluster?.trim();
    if (parent != null && parent.isNotEmpty) {
      if (child != null && child.isNotEmpty) {
        return '$parent › $child';
      }
      return parent;
    }
    return 'سایر';
  }

  factory ProductSearchItem.fromJson(Map<String, dynamic> json) {
    return ProductSearchItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      barcode: (json['barcode'] as String?) ?? '',
      productName: (json['productName'] as String?) ?? '',
      brand: json['brand'] as String?,
      cluster: json['cluster'] as String?,
      childCluster: json['childCluster'] as String?,
      pictureNew: json['pictureNew'] as String?,
      pictureOld: json['pictureOld'] as String?,
    );
  }
}

class ProductSearchResult {
  final String query;
  final int matchTotal;
  final int total;
  final List<ProductSearchFacet> facets;
  final List<ProductSearchItem> products;

  const ProductSearchResult({
    required this.query,
    required this.matchTotal,
    required this.total,
    required this.facets,
    required this.products,
  });

  factory ProductSearchResult.fromJson(Map<String, dynamic> json) {
    final rawFacets = json['facets'] as List<dynamic>? ?? const [];
    final rawProducts = json['products'] as List<dynamic>? ?? const [];

    return ProductSearchResult(
      query: (json['query'] as String?) ?? '',
      matchTotal: (json['matchTotal'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      facets: rawFacets
          .whereType<Map<String, dynamic>>()
          .map(ProductSearchFacet.fromJson)
          .toList(),
      products: rawProducts
          .whereType<Map<String, dynamic>>()
          .map(ProductSearchItem.fromJson)
          .toList(),
    );
  }
}

class ProductSearchService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  static Future<ProductSearchResult> search(
    String query, {
    String? cluster,
    int limit = 100,
  }) async {
    final params = <String, String>{
      'query': query,
      'limit': '$limit',
    };
    if (cluster != null && cluster.trim().isNotEmpty) {
      params['cluster'] = cluster.trim();
    }

    final response = await authGet(
      Uri.parse('$baseUrl/products/search').replace(
        queryParameters: params,
      ),
    );

    await throwIfUnauthorized(response.statusCode);
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to search products (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body);
    if (data is Map<String, dynamic>) {
      return ProductSearchResult.fromJson(data);
    }

    // Backward compatibility if API returns a bare array.
    if (data is List<dynamic>) {
      final products = data
          .whereType<Map<String, dynamic>>()
          .map(ProductSearchItem.fromJson)
          .toList();
      return ProductSearchResult(
        query: query,
        matchTotal: products.length,
        total: products.length,
        facets: const [],
        products: products,
      );
    }

    throw Exception('Unexpected search response format');
  }
}
