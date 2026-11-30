import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../services/auth_http_client.dart';
import '../../services/auth_session.dart';

class RankingProfileSummary {
  final String profileLabel;
  final String? activityLevelFa;
  final String? appetiteModeFa;
  final String? illnessesLabel;
  final String? preferencesLabel;
  final String? allergiesLabel;
  final String? waterLabel;

  RankingProfileSummary({
    required this.profileLabel,
    this.activityLevelFa,
    this.appetiteModeFa,
    this.illnessesLabel,
    this.preferencesLabel,
    this.allergiesLabel,
    this.waterLabel,
  });

  factory RankingProfileSummary.fromJson(Map<String, dynamic> json) {
    final rankingProfile =
        json['rankingProfile'] as Map<String, dynamic>? ?? {};
    final illnesses = (json['illnesses'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    final allergies = (json['allergies'] as List<dynamic>? ?? []);
    final preferences = (json['foodPreferences'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    String? illnessText;
    if (illnesses.isNotEmpty) {
      illnessText = illnesses
          .map((i) => (i['persianName'] as String?) ?? '')
          .where((s) => s.isNotEmpty)
          .join('، ');
    }

    String? prefText;
    if (preferences.isNotEmpty) {
      prefText = preferences
          .map((p) => (p['persianName'] as String?) ?? '')
          .where((s) => s.isNotEmpty)
          .join('، ');
    }

    String? allergyText;
    if (allergies.isEmpty) {
      allergyText = null;
    } else if (allergies.length == 1) {
      final a = allergies.first as Map<String, dynamic>;
      allergyText = (a['persianName'] as String?) ?? '۱ مورد';
    } else {
      allergyText = '${allergies.length} مورد';
    }

    final waterGlasses = json['waterIntakeGlasses'];
    String? waterText;
    if (waterGlasses != null) {
      final n = (waterGlasses as num).toInt();
      waterText = '$n لیوان';
    }

    return RankingProfileSummary(
      profileLabel: (rankingProfile['label'] as String?) ?? 'سالمترین',
      activityLevelFa: _activityLevelFa(json['activityLevel'] as String?),
      appetiteModeFa: _appetiteModeFa(json['appetiteMode'] as String?),
      illnessesLabel: illnessText,
      preferencesLabel: prefText,
      allergiesLabel: allergyText,
      waterLabel: waterText,
    );
  }

  static String? _activityLevelFa(String? level) {
    switch (level) {
      case 'SEDENTARY':
        return 'کم تحرک';
      case 'LOW':
        return 'کمی فعال';
      case 'MODERATE':
        return 'متوسط';
      case 'HIGH':
        return 'زیاد';
      case 'VERY_HIGH':
        return 'خیلی زیاد';
      default:
        return null;
    }
  }

  static String? _appetiteModeFa(String? mode) {
    switch (mode) {
      case 'LOW':
        return 'کم';
      case 'NORMAL':
        return 'معمولی';
      case 'HIGH':
        return 'زیاد';
      default:
        return null;
    }
  }
}

class RankingProfileService {
  static String get baseUrl => '${dotenv.env['BASE_URL']}/api';

  static Future<RankingProfileSummary> fetchProfile() async {
    final response = await authGet(
      Uri.parse('$baseUrl/products/ranking-profile'),
    );

    await throwIfUnauthorized(response.statusCode);
    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load ranking profile (${response.statusCode}): ${response.body}',
      );
    }

    final map = jsonDecode(response.body) as Map<String, dynamic>;
    return RankingProfileSummary.fromJson(map);
  }
}
