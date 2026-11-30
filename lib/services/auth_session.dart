import 'package:flutter/material.dart';

import '../screens/authentication_page/phone_number_page.dart';
import 'auth_storage.dart';

/// Root navigator used for session-expired redirects without a BuildContext.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

const sessionExpiredMessage =
    '401 Unauthorized - Session expired. Please sign in again.';

class SessionExpiredException implements Exception {
  @override
  String toString() => sessionExpiredMessage;
}

bool isSessionExpiredError(Object error) {
  final text = error.toString();
  return text.contains('401 Unauthorized') ||
      text.contains('Session expired') ||
      text.contains('No userId found');
}

Future<void> throwIfUnauthorized(int statusCode) async {
  if (statusCode == 401) {
    await AuthStorage.clearTokens();
    notifySessionExpired();
    throw SessionExpiredException();
  }
}

void redirectToLogin([BuildContext? context]) {
  final navigator = context != null
      ? Navigator.of(context, rootNavigator: true)
      : appNavigatorKey.currentState;
  if (navigator == null) return;

  navigator.pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => const PhoneNumberPage()),
    (route) => false,
  );
}

/// Returns true when the user was redirected to login.
bool handleSessionExpired(BuildContext context, Object error) {
  if (!isSessionExpiredError(error)) {
    return false;
  }
  redirectToLogin(context);
  return true;
}

bool _redirectScheduled = false;

/// Clears session and navigates to login once (safe to call from http layer).
void notifySessionExpired() {
  if (_redirectScheduled) return;
  _redirectScheduled = true;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    _redirectScheduled = false;
    redirectToLogin();
  });
}
