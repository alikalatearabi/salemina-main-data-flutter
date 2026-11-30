import 'package:flutter/foundation.dart';

/// Title of the user's current plan (null = free). Source of truth is the server;
/// kept here so UI can listen and auth code can reset it on logout.
final ValueNotifier<String?> activePlan = ValueNotifier<String?>(null);
