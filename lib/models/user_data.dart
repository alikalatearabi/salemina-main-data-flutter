import 'package:shamsi_date/shamsi_date.dart';

class UserData {
  // Singleton instance map keyed by userId
  static final Map<int, UserData> _instances = {};

  // Factory constructor to get instance by userId
  static UserData getInstance(int userId) {
    _instances[userId] ??= UserData._internal(userId);
    return _instances[userId]!;
  }

  // Private constructor
  UserData._internal(this.userId);

  // User identification
  final int userId;

  // Basic info
  String? name;
  String? gender;
  int? birthYear;
  int? birthMonth;
  int? birthDay;

  // Physical attributes
  int? height; // in cm
  double? weight; // in kg
  double? idealWeight; // in kg

  // Health info
  int? activityLevelId;
  List<Map<String, dynamic>> selectedIllnesses = [];

  // Dietary preferences
  String? appetiteLevel;
  String? dietType;
  List<String> allergies = [];
  int? waterIntake; // glasses per day

  // Helper method to check if basic info is complete
  bool get hasCompletedBasicInfo =>
      name != null &&
      gender != null &&
      birthYear != null &&
      birthMonth != null &&
      birthDay != null;
      
  // Helper method to check if physical attributes are complete
  bool get hasCompletedPhysicalAttributes =>
      height != null && weight != null && idealWeight != null;
      
  // Helper method to check if health info is complete
  bool get hasCompletedHealthInfo =>
      activityLevelId != null;
      
  // Illnesses as the server stores them: {id, level}. The disease page matches them to its own list.
  List<Map<String, dynamic>> serverIllnesses = [];

  /// Fill from `GET /auth/me` (data part) so the edit screens show what is saved.
  void applyServer(Map<String, dynamic> d) {
    num? n(String k) => d[k] is num ? d[k] as num : null;
    name = d['name'] as String? ?? name;
    if (d['gender'] == 'MALE') gender = 'man';
    if (d['gender'] == 'FEMALE') gender = 'woman';
    final born = DateTime.tryParse('${d['birthDate']}');
    if (born != null) {
      final j = Gregorian.fromDateTime(born).toJalali();
      birthYear = j.year;
      birthMonth = j.month;
      birthDay = j.day;
    }
    height = n('height')?.round() ?? height;
    weight = n('weight')?.toDouble() ?? weight;
    idealWeight = n('idealWeight')?.toDouble() ?? idealWeight;
    // same numbering as DiseaseService.getActivityLevelString
    activityLevelId = const {'SEDENTARY': 1, 'LOW': 2, 'MODERATE': 3, 'HIGH': 4, 'VERY_HIGH': 5}[d['activityLevel']] ?? activityLevelId;
    appetiteLevel = d['appetiteMode'] as String? ?? appetiteLevel;
    waterIntake = n('waterIntake')?.round() ?? waterIntake;
    allergies = [for (final a in (d['allergies'] as List? ?? [])) '${a['id']}'];
    serverIllnesses = [for (final i in (d['illnesses'] as List? ?? [])) {'id': i['id'], 'level': '${i['level']}'}];
    final prefs = d['foodPreferences'] as List? ?? [];
    if (prefs.isNotEmpty) {
      final p = prefs.first as Map;
      final fa = (p['persianName'] as String?) ?? '';
      dietType = fa.isNotEmpty ? fa : p['name'] as String?;
    }
  }

  // Clear data when needed (e.g., logout)
  void clear() {
    name = null;
    gender = null;
    birthYear = null;
    birthMonth = null;
    birthDay = null;
    height = null;
    weight = null;
    idealWeight = null;
    activityLevelId = null;
    selectedIllnesses.clear();
    serverIllnesses.clear();
    appetiteLevel = null;
    dietType = null;
    allergies.clear();
    waterIntake = null;
  }
} 