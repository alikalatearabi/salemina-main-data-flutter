import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_http_client.dart';
import 'subscription_state.dart';
export 'subscription_state.dart';

class PlanOption {
  final String code, title;
  final int months, price, pricePerMonth, discountPercent;
  final String? tag;
  final bool isDefault;

  const PlanOption({
    required this.code,
    required this.title,
    required this.months,
    required this.price,
    required this.pricePerMonth,
    required this.discountPercent,
    this.tag,
    this.isDefault = false,
  });

  factory PlanOption.fromJson(Map<String, dynamic> j) => PlanOption(
        code: j['code'] as String,
        title: j['title'] as String,
        months: j['months'] as int,
        price: j['price'] as int,
        pricePerMonth: j['pricePerMonth'] as int,
        discountPercent: j['discountPercent'] as int,
        tag: j['tag'] as String?,
        isDefault: j['isDefault'] == true,
      );
}

class SubscriptionService {
  static String get _base => '${dotenv.env['BASE_URL']}/api/subscriptions';

  static Future<List<PlanOption>> fetchPlans() async {
    final res = await authGet(Uri.parse('$_base/plans'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load plans: ${res.body}');
    }
    final list = (jsonDecode(res.body)['plans'] as List).cast<Map<String, dynamic>>();
    return list.map(PlanOption.fromJson).toList();
  }

  /// Reads the current subscription and updates [activePlan]. Never throws.
  static Future<void> refresh() async {
    try {
      final res = await authGet(Uri.parse('$_base/me'));
      if (res.statusCode != 200) return;
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      activePlan.value = j['subscriptionType'] == 'pro' ? j['planTitle'] as String? : null;
    } catch (_) {}
  }

  /// Starts a purchase. Returns the gateway URL to open, or null when already paid
  /// (demo provider). Throws on failure.
  static Future<String?> checkout(String planCode) async {
    final res = await authPost(
      Uri.parse('$_base/checkout'),
      body: jsonEncode({'plan': planCode}),
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Checkout failed: ${res.body}');
    }
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    final status = j['status'] as Map<String, dynamic>;
    if (status['subscriptionType'] == 'pro') {
      activePlan.value = status['planTitle'] as String?;
    }
    return j['paid'] == true ? null : j['paymentUrl'] as String?;
  }
}
