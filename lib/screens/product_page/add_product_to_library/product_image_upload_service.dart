import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../../services/auth_http_client.dart';
import '../../../services/auth_session.dart';
import '../../../services/auth_storage.dart';

/// Uploads a local image file to MinIO via `POST /api/uploads/product-image`
/// and returns the public URL for [pictureNew].
class ProductImageUploadService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  static MediaType _contentTypeFor(File file) {
    final name = file.path.split('/').last.toLowerCase();
    if (name.endsWith('.png')) return MediaType('image', 'png');
    if (name.endsWith('.webp')) return MediaType('image', 'webp');
    if (name.endsWith('.heic') || name.endsWith('.heif')) {
      return MediaType('image', 'heic');
    }
    // Camera captures on Android often lack a useful extension/MIME.
    return MediaType('image', 'jpeg');
  }

  static String _uploadFilename(File file) {
    final name = file.path.split('/').last;
    if (name.contains('.')) return name;
    return 'product_${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  static Future<http.Response> _send(File file) async {
    final token = await AuthStorage.getAccessToken();
    final uri = Uri.parse('$baseUrl/uploads/product-image');
    final request = http.MultipartRequest('POST', uri);
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        file.path,
        filename: _uploadFilename(file),
        contentType: _contentTypeFor(file),
      ),
    );
    final streamed = await request.send();
    return http.Response.fromStream(streamed);
  }

  static String? _parseErrorMessage(String body) {
    try {
      final map = jsonDecode(body);
      if (map is Map<String, dynamic>) {
        final message = map['message'];
        if (message is String && message.trim().isNotEmpty) {
          return message.trim();
        }
        if (message is List && message.isNotEmpty) {
          return message.first.toString();
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<String> uploadProductImage(File file) async {
    var response = await _send(file);

    if (response.statusCode == 401) {
      final refreshed = await tryRefreshAccessToken();
      if (refreshed) {
        response = await _send(file);
      }
    }

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      notifySessionExpired();
      throw SessionExpiredException();
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      final parsed = _parseErrorMessage(response.body);
      throw Exception(
        parsed ??
            'بارگذاری تصویر ناموفق (${response.statusCode})',
      );
    }

    final map = jsonDecode(response.body) as Map<String, dynamic>;
    final url = map['url'] as String?;
    if (url == null || url.trim().isEmpty) {
      throw Exception('پاسخ سرور بدون آدرس تصویر بود');
    }
    return url.trim();
  }
}
