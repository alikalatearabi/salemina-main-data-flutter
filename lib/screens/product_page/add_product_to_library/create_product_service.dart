import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../services/auth_http_client.dart';
import '../../../services/auth_storage.dart';

class CreateProductConflictException implements Exception {
  final String message;
  CreateProductConflictException(this.message);

  @override
  String toString() => message;
}

class CreateProductService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  /// Creates a product via `POST /api/products`. Body keys match [CreateProductDto] (camelCase).
  static Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final response = await authPost(
      Uri.parse('$baseUrl/products'),
      body: jsonEncode(body),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode == 409) {
      final msg = _parseMessage(response.body) ??
          'محصولی با این بارکد از قبل ثبت شده است.';
      throw CreateProductConflictException(msg);
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'ثبت محصول ناموفق (${response.statusCode}): ${response.body}',
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static String? _parseMessage(String body) {
    try {
      final map = jsonDecode(body) as Map<String, dynamic>;
      return map['message'] as String?;
    } catch (_) {
      return null;
    }
  }
}
