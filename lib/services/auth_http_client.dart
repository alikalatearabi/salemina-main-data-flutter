import 'dart:async';
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import '../screens/buy_subscription/buy_subscription_manager.dart';
import 'auth_session.dart';
import 'auth_storage.dart';

Future<Map<String, String>> _buildAuthHeaders(
    {Map<String, String>? extra}) async {
  final token = await AuthStorage.getAccessToken();
  final headers = <String, String>{
    'Content-Type': 'application/json',
    if (extra != null) ...extra,
  };
  if (token != null) {
    headers['Authorization'] = 'Bearer $token';
  }
  return headers;
}

Completer<bool>? _refreshInFlight;

bool _isRefreshUri(Uri uri) {
  final path = uri.path;
  return path.endsWith('/auth/refresh') || path.contains('/auth/refresh');
}

/// Exchanges the stored refresh token for a new access/refresh pair.
/// Concurrent callers share one in-flight request.
Future<bool> tryRefreshAccessToken() async {
  if (_refreshInFlight != null) {
    return _refreshInFlight!.future;
  }

  final completer = Completer<bool>();
  _refreshInFlight = completer;

  try {
    final refreshToken = await AuthStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      completer.complete(false);
      return false;
    }

    final baseUrl = '${dotenv.env['BASE_URL']}/api';
    final response = await http.post(
      Uri.parse('$baseUrl/auth/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      completer.complete(false);
      return false;
    }

    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic>) {
      completer.complete(false);
      return false;
    }

    final access = body['accessToken'] as String?;
    final refresh = body['refreshToken'] as String?;
    if (access == null ||
        access.isEmpty ||
        refresh == null ||
        refresh.isEmpty) {
      completer.complete(false);
      return false;
    }

    await AuthStorage.saveTokens(access, refresh);
    completer.complete(true);
    return true;
  } catch (_) {
    completer.complete(false);
    return false;
  } finally {
    if (identical(_refreshInFlight, completer)) {
      _refreshInFlight = null;
    }
  }
}

Future<http.Response> _sendWithRefresh(
  Future<http.Response> Function() send, {
  required Uri uri,
}) async {
  final first = await send();
  // These load by themselves and draw their own locked state, no dialog.
  if (first.statusCode == 402 &&
      !uri.path.contains('/dashboard/') &&
      !uri.path.endsWith('/alternatives')) {
    _showLimitDialog(first);
  }
  if (first.statusCode != 401 || _isRefreshUri(uri)) {
    return first;
  }

  final refreshed = await tryRefreshAccessToken();
  if (!refreshed) {
    await AuthStorage.clearTokens();
    notifySessionExpired();
    return first;
  }

  return send();
}

Future<http.Response> authPost(
  Uri uri, {
  Map<String, String>? headers,
  Object? body,
}) async {
  return _sendWithRefresh(
    () async {
      final mergedHeaders = await _buildAuthHeaders(extra: headers);
      return http.post(uri, headers: mergedHeaders, body: body);
    },
    uri: uri,
  );
}

Future<http.Response> authGet(
  Uri uri, {
  Map<String, String>? headers,
}) async {
  return _sendWithRefresh(
    () async {
      final mergedHeaders = await _buildAuthHeaders(extra: headers);
      return http.get(uri, headers: mergedHeaders);
    },
    uri: uri,
  );
}

Future<http.Response> authPut(
  Uri uri, {
  Map<String, String>? headers,
  Object? body,
}) async {
  return _sendWithRefresh(
    () async {
      final mergedHeaders = await _buildAuthHeaders(extra: headers);
      return http.put(uri, headers: mergedHeaders, body: body);
    },
    uri: uri,
  );
}

bool _limitDialogOpen = false;

/// Free-tier limit reached (HTTP 402): show the server's Persian message and offer the plans.
void _showLimitDialog(http.Response res) {
  final context = appNavigatorKey.currentContext;
  if (context == null || _limitDialogOpen) return;
  String message = 'این امکان مخصوص اشتراک Pro است.';
  try {
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (body is Map && body['message'] is String) {
      final server = body['message'] as String;
      // The server text embeds the feature name in «», rebuild it cleanly.
      final label = RegExp('«(.+?)»').firstMatch(server)?.group(1);
      if (label != null && body['code'] == 'LIMIT_REACHED') {
        message = 'سهمیه‌ی رایگان امروزِ «$label» تمام شد.\n'
            'برای استفاده‌ی نامحدود، اشتراک تهیه کنید.';
      } else if (label != null && body['code'] == 'PRO_REQUIRED') {
        message = '«$label» فقط برای کاربران دارای اشتراک فعال است.\n'
            'برای استفاده، اشتراک تهیه کنید.';
      } else {
        message = server;
      }
    }
  } catch (_) {}
  _limitDialogOpen = true;
  const green = Color(0xFF018A08);
  showDialog<void>(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'محدودیت استفاده',
          style: TextStyle(
              color: Color(0xFF013C04),
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        content: Text(
          message,
          textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 15, height: 1.8),
        ),
        actionsAlignment: MainAxisAlignment.start,
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: green),
            onPressed: () {
              Navigator.pop(ctx);
              showSalminaPurchaseModals(context);
            },
            child: const Text('خرید اشتراک'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: green),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('بعداً'),
          ),
        ],
      ),
    ),
  ).whenComplete(() => _limitDialogOpen = false);
}
