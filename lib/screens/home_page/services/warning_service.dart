import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../services/auth_http_client.dart';
import '../../../services/auth_storage.dart';
import '../models/health_warning.dart';

/// Fetches active health warnings for the signed-in user from
/// `GET /home/:userId/warnings`. Replaces the previous mock service.
class WarningService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  int _toInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.round();
    return int.tryParse(value.toString()) ?? fallback;
  }

  int? _extractUserIdFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      var payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      while (payload.length % 4 != 0) {
        payload += '=';
      }
      final decoded = utf8.decode(base64Decode(payload));
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      final sub = map['sub'];
      if (sub is num) return sub.toInt();
      return int.tryParse(sub?.toString() ?? '');
    } catch (_) {
      return null;
    }
  }

  Future<int> _requireUserId() async {
    int? userId = await AuthStorage.getUserId();
    if (userId == null) {
      final token = await AuthStorage.getAccessToken();
      if (token != null) {
        userId = _extractUserIdFromJwt(token);
        if (userId != null) {
          await AuthStorage.saveUserId(userId);
        }
      }
    }
    if (userId == null) {
      throw Exception('No userId found. Please sign in again.');
    }
    return userId;
  }

  Future<List<HealthWarning>> getHealthWarnings() async {
    final userId = await _requireUserId();
    final response = await authGet(
      Uri.parse('$baseUrl/home/$userId/warnings'),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
          '401 Unauthorized - Session expired. Please sign in again.');
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch warnings (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (body['warnings'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(HealthWarning.fromJson)
        .toList();
    return list;
  }
}
