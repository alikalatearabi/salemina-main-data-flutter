import 'package:flutter/foundation.dart';

/// Signals that home dashboard stats should be reloaded from the API.
class HomeRefreshNotifier {
  HomeRefreshNotifier._();

  static final HomeRefreshNotifier instance = HomeRefreshNotifier._();

  final ValueNotifier<int> tick = ValueNotifier(0);

  void requestRefresh() {
    tick.value++;
  }
}
