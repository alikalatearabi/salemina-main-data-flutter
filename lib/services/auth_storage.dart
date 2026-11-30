import 'subscription_state.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userIdKey = 'user_id';

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  static Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  static Future<String?> getAccessToken() async {
    try {
      return await _storage
          .read(key: _accessTokenKey)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('AuthStorage.getAccessToken failed: $e');
      return null;
    }
  }

  static Future<String?> getRefreshToken() async {
    try {
      return await _storage
          .read(key: _refreshTokenKey)
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('AuthStorage.getRefreshToken failed: $e');
      return null;
    }
  }

  static Future<void> clearTokens() async {
    activePlan.value = null; // don't show the previous user's subscription
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userIdKey);
  }

  static Future<void> saveUserId(int userId) async {
    await _storage.write(key: _userIdKey, value: userId.toString());
  }

  static Future<int?> getUserId() async {
    final value = await _storage.read(key: _userIdKey);
    if (value == null) return null;
    return int.tryParse(value);
  }

  static int? _userIdFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      var payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      while (payload.length % 4 != 0) {
        payload += '=';
      }
      final map = jsonDecode(utf8.decode(base64Decode(payload)))
          as Map<String, dynamic>;
      final sub = map['sub'];
      if (sub is int) return sub;
      if (sub is num) return sub.toInt();
      return int.tryParse(sub?.toString() ?? '');
    } catch (_) {
      return null;
    }
  }

  /// Returns stored user id, or extracts it from the JWT and persists it.
  static Future<int?> resolveUserId() async {
    final stored = await getUserId();
    if (stored != null) return stored;

    final token = await getAccessToken();
    if (token == null) return null;

    final fromJwt = _userIdFromJwt(token);
    if (fromJwt != null) {
      await saveUserId(fromJwt);
    }
    return fromJwt;
  }

  static Future<void> writeString(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  static Future<String?> readString(String key) {
    return _storage.read(key: key);
  }

  static Future<void> deleteKey(String key) async {
    await _storage.delete(key: key);
  }
}

