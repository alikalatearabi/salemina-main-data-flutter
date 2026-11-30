import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../services/auth_http_client.dart';
import '../../../services/auth_storage.dart';

class DailyDashboardData {
  final String date;
  final double totalCalories;
  final double totalFat;
  final double totalSugar;
  final double totalSalt;
  final double totalTransFattyAcids;
  final double recommendedCalories;
  final double recommendedFat;
  final double recommendedSugar;
  final double recommendedSalt;
  final double recommendedTransFattyAcids;
  // "Salemina effect": simulated consumption if the user had picked the
  // healthiest alternative in each cluster. Null when not requested.
  final double? simulatedCalories;
  final double? simulatedFat;
  final double? simulatedSugar;
  final double? simulatedSalt;
  final double? simulatedTransFattyAcids;

  const DailyDashboardData({
    required this.date,
    required this.totalCalories,
    required this.totalFat,
    required this.totalSugar,
    required this.totalSalt,
    required this.totalTransFattyAcids,
    required this.recommendedCalories,
    required this.recommendedFat,
    required this.recommendedSugar,
    required this.recommendedSalt,
    required this.recommendedTransFattyAcids,
    this.simulatedCalories,
    this.simulatedFat,
    this.simulatedSugar,
    this.simulatedSalt,
    this.simulatedTransFattyAcids,
  });
}

class WeeklySummaryPoint {
  final String date;
  final double calories;
  final double fat;
  final double sugar;
  final double salt;
  final double transFattyAcids;

  const WeeklySummaryPoint({
    required this.date,
    required this.calories,
    required this.fat,
    required this.sugar,
    required this.salt,
    required this.transFattyAcids,
  });
}

class WeeklyDashboardData {
  final String startDate;
  final String endDate;
  final List<WeeklySummaryPoint> dailySummaries;
  final double recommendedCalories;
  final double recommendedFat;
  final double recommendedSugar;
  final double recommendedSalt;
  final double recommendedTransFattyAcids;
  final List<WeeklySummaryPoint> simulatedDailySummaries;

  const WeeklyDashboardData({
    required this.startDate,
    required this.endDate,
    required this.dailySummaries,
    required this.recommendedCalories,
    required this.recommendedFat,
    required this.recommendedSugar,
    required this.recommendedSalt,
    required this.recommendedTransFattyAcids,
    this.simulatedDailySummaries = const [],
  });
}

class MonthlySummaryPoint {
  final String startDate;
  final String endDate;
  final double calories;
  final double fat;
  final double sugar;
  final double salt;
  final double transFattyAcids;

  const MonthlySummaryPoint({
    required this.startDate,
    required this.endDate,
    required this.calories,
    required this.fat,
    required this.sugar,
    required this.salt,
    required this.transFattyAcids,
  });
}

class MonthlyDashboardData {
  final int year;
  final int month;
  final String startDate;
  final String endDate;
  final List<MonthlySummaryPoint> weeklySummaries;
  final double recommendedCalories;
  final double recommendedFat;
  final double recommendedSugar;
  final double recommendedSalt;
  final double recommendedTransFattyAcids;
  final List<MonthlySummaryPoint> simulatedWeeklySummaries;

  const MonthlyDashboardData({
    required this.year,
    required this.month,
    required this.startDate,
    required this.endDate,
    required this.weeklySummaries,
    required this.recommendedCalories,
    required this.recommendedFat,
    required this.recommendedSugar,
    required this.recommendedSalt,
    required this.recommendedTransFattyAcids,
    this.simulatedWeeklySummaries = const [],
  });
}

class YearlyDashboardData {
  final int year;
  final List<double> caloriesByMonth;
  final List<double> fatByMonth;
  final List<double> sugarByMonth;
  final List<double> saltByMonth;
  final List<double> transFattyAcidsByMonth;
  final double recommendedCalories;
  final double recommendedFat;
  final double recommendedSugar;
  final double recommendedSalt;
  final double recommendedTransFattyAcids;
  final List<double> simulatedCaloriesByMonth;
  final List<double> simulatedFatByMonth;
  final List<double> simulatedSugarByMonth;
  final List<double> simulatedSaltByMonth;
  final List<double> simulatedTransFattyAcidsByMonth;

  const YearlyDashboardData({
    required this.year,
    required this.caloriesByMonth,
    required this.fatByMonth,
    required this.sugarByMonth,
    required this.saltByMonth,
    required this.transFattyAcidsByMonth,
    required this.recommendedCalories,
    required this.recommendedFat,
    required this.recommendedSugar,
    required this.recommendedSalt,
    required this.recommendedTransFattyAcids,
    this.simulatedCaloriesByMonth = const [],
    this.simulatedFatByMonth = const [],
    this.simulatedSugarByMonth = const [],
    this.simulatedSaltByMonth = const [],
    this.simulatedTransFattyAcidsByMonth = const [],
  });
}

class DashboardService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  int _toInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.round();
    return int.tryParse(value.toString()) ?? fallback;
  }

  double _toDouble(dynamic value, {double fallback = 0}) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  int? _extractUserIdFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      var payload = parts[1];
      payload = payload.replaceAll('-', '+').replaceAll('_', '/');
      while (payload.length % 4 != 0) {
        payload += '=';
      }
      final decoded = utf8.decode(base64Decode(payload));
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      final sub = _toInt(map['sub'], fallback: -1);
      return sub == -1 ? null : sub;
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

  Future<DailyDashboardData> fetchDailySummary({DateTime? date}) async {
    final userId = await _requireUserId();
    final params = <String>[];
    if (date != null) {
      params.add('date=${date.toIso8601String().split('T').first}');
    }
    params.add('saleminaEffect=true');
    final query = '?${params.join('&')}';

    final response = await authGet(
      Uri.parse('$baseUrl/nutrition/dashboard/daily/$userId$query'),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception('401 Unauthorized - Session expired. Please sign in again.');
    }

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch daily dashboard (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final recommended = (body['recommended'] as Map<String, dynamic>? ?? {});
    final simulated = (body['withAlternatives'] as Map<String, dynamic>?);

    return DailyDashboardData(
      date: (body['date'] as String?) ?? '',
      totalCalories: _toDouble(body['totalCalories']),
      totalFat: _toDouble(body['totalFat']),
      totalSugar: _toDouble(body['totalSugar']),
      totalSalt: _toDouble(body['totalSalt']),
      totalTransFattyAcids: _toDouble(body['totalTransFattyAcids']),
      recommendedCalories: _toDouble(recommended['calories'], fallback: 2000),
      recommendedFat: _toDouble(recommended['fat'], fallback: 70),
      recommendedSugar: _toDouble(recommended['sugar'], fallback: 30),
      recommendedSalt: _toDouble(recommended['salt'], fallback: 5),
      recommendedTransFattyAcids:
          _toDouble(recommended['transfattyAcids'], fallback: 2),
      simulatedCalories: simulated == null ? null : _toDouble(simulated['calories']),
      simulatedFat: simulated == null ? null : _toDouble(simulated['fat']),
      simulatedSugar: simulated == null ? null : _toDouble(simulated['sugar']),
      simulatedSalt: simulated == null ? null : _toDouble(simulated['salt']),
      simulatedTransFattyAcids:
          simulated == null ? null : _toDouble(simulated['transfattyAcids']),
    );
  }

  Future<WeeklyDashboardData> fetchWeeklySummary({DateTime? endDate}) async {
    final userId = await _requireUserId();
    final params = <String>[];
    if (endDate != null) {
      params.add('endDate=${endDate.toIso8601String().split('T').first}');
    }
    params.add('saleminaEffect=true');
    final query = '?${params.join('&')}';

    final response = await authGet(
      Uri.parse('$baseUrl/nutrition/dashboard/weekly/$userId$query'),
    );

    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception('401 Unauthorized - Session expired. Please sign in again.');
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch weekly dashboard (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final daily = (body['dailySummaries'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(
          (e) => WeeklySummaryPoint(
            date: (e['date'] as String?) ?? '',
            calories: _toDouble(e['calories']),
            fat: _toDouble(e['fat']),
            sugar: _toDouble(e['sugar']),
            salt: _toDouble(e['salt']),
            transFattyAcids: _toDouble(e['transfattyAcids']),
          ),
        )
        .toList();

    final simulatedDaily =
        (body['simulatedDailySummaries'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(
              (e) => WeeklySummaryPoint(
                date: (e['date'] as String?) ?? '',
                calories: _toDouble(e['calories']),
                fat: _toDouble(e['fat']),
                sugar: _toDouble(e['sugar']),
                salt: _toDouble(e['salt']),
                transFattyAcids: _toDouble(e['transfattyAcids']),
              ),
            )
            .toList();

    final recommended = await _recommendedFrom(body);
    return WeeklyDashboardData(
      startDate: (body['startDate'] as String?) ?? '',
      endDate: (body['endDate'] as String?) ?? '',
      dailySummaries: daily,
      recommendedCalories: recommended.calories,
      recommendedFat: recommended.fat,
      recommendedSugar: recommended.sugar,
      recommendedSalt: recommended.salt,
      recommendedTransFattyAcids: recommended.transFattyAcids,
      simulatedDailySummaries: simulatedDaily,
    );
  }

  Future<MonthlyDashboardData> fetchMonthlySummary({
    int? year,
    int? month,
  }) async {
    final userId = await _requireUserId();
    final params = <String>[];
    if (month != null) params.add('month=$month');
    if (year != null) params.add('year=$year');
    params.add('saleminaEffect=true');
    final query = '?${params.join('&')}';

    final response = await authGet(
      Uri.parse('$baseUrl/nutrition/dashboard/monthly/$userId$query'),
    );
    if (response.statusCode == 401) {
      await AuthStorage.clearTokens();
      throw Exception('401 Unauthorized - Session expired. Please sign in again.');
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to fetch monthly dashboard (${response.statusCode}): ${response.body}',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    MonthlySummaryPoint parsePoint(Map<String, dynamic> e) {
      return MonthlySummaryPoint(
        startDate: (e['startDate'] as String?) ?? '',
        endDate: (e['endDate'] as String?) ?? '',
        calories: _toDouble(e['calories']),
        fat: _toDouble(e['fat']),
        sugar: _toDouble(e['sugar']),
        salt: _toDouble(e['salt']),
        transFattyAcids: _toDouble(e['transfattyAcids']),
      );
    }

    final weeks = (body['weeklySummaries'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(parsePoint)
        .toList();
    final simulatedWeeks =
        (body['simulatedWeeklySummaries'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(parsePoint)
            .toList();

    final recommended = await _recommendedFrom(body);
    return MonthlyDashboardData(
      year: _toInt(body['year']),
      month: _toInt(body['month']),
      startDate: (body['startDate'] as String?) ?? '',
      endDate: (body['endDate'] as String?) ?? '',
      weeklySummaries: weeks,
      recommendedCalories: recommended.calories,
      recommendedFat: recommended.fat,
      recommendedSugar: recommended.sugar,
      recommendedSalt: recommended.salt,
      recommendedTransFattyAcids: recommended.transFattyAcids,
      simulatedWeeklySummaries: simulatedWeeks,
    );
  }

  Future<YearlyDashboardData> fetchYearlySummary({int? year}) async {
    final now = DateTime.now();
    final targetYear = year ?? now.year;
    final monthlyFutures = List.generate(
      12,
      (index) => fetchMonthlySummary(year: targetYear, month: index + 1),
    );
    final monthlyResults = await Future.wait(monthlyFutures);

    return YearlyDashboardData(
      year: targetYear,
      caloriesByMonth: monthlyResults
          .map((m) => m.weeklySummaries.fold(0.0, (sum, w) => sum + w.calories))
          .toList(),
      fatByMonth: monthlyResults
          .map((m) => m.weeklySummaries.fold(0.0, (sum, w) => sum + w.fat))
          .toList(),
      sugarByMonth: monthlyResults
          .map((m) => m.weeklySummaries.fold(0.0, (sum, w) => sum + w.sugar))
          .toList(),
      saltByMonth: monthlyResults
          .map((m) => m.weeklySummaries.fold(0.0, (sum, w) => sum + w.salt))
          .toList(),
      transFattyAcidsByMonth: monthlyResults
          .map((m) => m.weeklySummaries.fold(0.0, (sum, w) => sum + w.transFattyAcids))
          .toList(),
      recommendedCalories: monthlyResults.first.recommendedCalories,
      recommendedFat: monthlyResults.first.recommendedFat,
      recommendedSugar: monthlyResults.first.recommendedSugar,
      recommendedSalt: monthlyResults.first.recommendedSalt,
      recommendedTransFattyAcids: monthlyResults.first.recommendedTransFattyAcids,
      simulatedCaloriesByMonth: monthlyResults
          .map((m) =>
              m.simulatedWeeklySummaries.fold(0.0, (sum, w) => sum + w.calories))
          .toList(),
      simulatedFatByMonth: monthlyResults
          .map((m) =>
              m.simulatedWeeklySummaries.fold(0.0, (sum, w) => sum + w.fat))
          .toList(),
      simulatedSugarByMonth: monthlyResults
          .map((m) =>
              m.simulatedWeeklySummaries.fold(0.0, (sum, w) => sum + w.sugar))
          .toList(),
      simulatedSaltByMonth: monthlyResults
          .map((m) =>
              m.simulatedWeeklySummaries.fold(0.0, (sum, w) => sum + w.salt))
          .toList(),
      simulatedTransFattyAcidsByMonth: monthlyResults
          .map((m) => m.simulatedWeeklySummaries
              .fold(0.0, (sum, w) => sum + w.transFattyAcids))
          .toList(),
    );
  }

  Future<({
    double calories,
    double fat,
    double sugar,
    double salt,
    double transFattyAcids,
  })> _recommendedFrom(Map<String, dynamic> body) async {
    final recommended = body['recommended'] as Map<String, dynamic>?;
    if (recommended != null) {
      return (
        calories: _toDouble(recommended['calories'], fallback: 2000),
        fat: _toDouble(recommended['fat'], fallback: 70),
        sugar: _toDouble(recommended['sugar'], fallback: 30),
        salt: _toDouble(recommended['salt'], fallback: 5),
        transFattyAcids: _toDouble(recommended['transfattyAcids'], fallback: 2),
      );
    }
    final daily = await fetchDailySummary();
    return (
      calories: daily.recommendedCalories,
      fat: daily.recommendedFat,
      sugar: daily.recommendedSugar,
      salt: daily.recommendedSalt,
      transFattyAcids: daily.recommendedTransFattyAcids,
    );
  }
}
