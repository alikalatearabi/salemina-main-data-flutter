import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'auth_http_client.dart';
import '../models/user_data.dart';
import 'auth_storage.dart';

/// Iran mobile: `+98912…` / `009812…` → `0912…` for UI (RTL shows `+` oddly).
String normalizeIranMobileForDisplay(String raw) {
  final s = raw.trim();
  if (s.startsWith('+98')) {
    return '0${s.substring(3)}';
  }
  if (s.startsWith('0098')) {
    return '0${s.substring(4)}';
  }
  return s;
}

/// Public profile fields returned by `GET /api/users/me`.
class ProfileUser {
  final int id;
  final String? name;
  final String? email;
  final String phone;
  final String? avatarUrl;

  ProfileUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
  });

  factory ProfileUser.fromJson(Map<String, dynamic> json) {
    return ProfileUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: normalizeIranMobileForDisplay((json['phone'] as String?) ?? ''),
      avatarUrl: json['avatarUrl'] as String?,
    );
  }
}

/// Step 1: load authenticated user for the profile tab.
class ProfileService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  static Future<ProfileUser> fetchCurrentUser() async {
    final response = await authGet(Uri.parse('$baseUrl/users/me'));

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load profile (${response.statusCode}): ${response.body}',
      );
    }

    final map = jsonDecode(response.body) as Map<String, dynamic>;
    return ProfileUser.fromJson(map);
  }

  /// Loads the saved health info into [UserData] before the edit screens open.
  /// If the request fails the screens just show what the app already has.
  static Future<void> loadIntoUserData(int userId) async {
    try {
      final response = await authGet(Uri.parse('$baseUrl/auth/me'));
      if (response.statusCode != 200) return;
      final data = (jsonDecode(response.body) as Map<String, dynamic>)['data'] as Map<String, dynamic>;
      UserData.getInstance(userId).applyServer(data);
    } catch (_) {}
  }

  /// `PUT /api/users/:id` — only `name` and `email` (phone is not editable here).
  static Future<ProfileUser> updateProfile(
    int userId, {
    required String? name,
    required String? email,
    String? avatarUrl,
  }) async {
    final uri = Uri.parse('$baseUrl/users/$userId');
    final body = jsonEncode(<String, dynamic>{
      'name': name,
      'email': email,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    });
    final response = await authPut(uri, body: body);

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception(
        '401 Unauthorized - Session expired. Please sign in again.',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update profile (${response.statusCode}): ${response.body}',
      );
    }

    final map = jsonDecode(response.body) as Map<String, dynamic>;
    return ProfileUser.fromJson(map);
  }
}
