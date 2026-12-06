import 'dart:convert';

/// Turns an exception into a sentence a user can read. Keeps the server's own
/// Persian message when there is one, never shows raw exception or JSON text.
String friendlyError(Object? error) {
  final raw = '$error';
  final start = raw.indexOf('{');
  if (start >= 0) {
    try {
      final body = jsonDecode(raw.substring(start));
      final message = body is Map ? body['message'] : null;
      if (message is String && _persian.hasMatch(message)) return message;
    } catch (_) {}
  }
  if (raw.contains('SocketException') ||
      raw.contains('ClientException') ||
      raw.contains('TimeoutException')) {
    return 'اتصال اینترنت را بررسی کنید.';
  }
  final text = raw.replaceFirst(RegExp(r'^Exception:\s*'), '');
  // A plain Persian message thrown by our own code is already fine.
  if (start < 0 && _persian.hasMatch(text) && !_latinWord.hasMatch(text)) {
    return text;
  }
  return 'مشکلی پیش آمد. دوباره تلاش کنید.';
}

final _persian = RegExp(r'[؀-ۿ]');
final _latinWord = RegExp(r'[A-Za-z]{4,}');
