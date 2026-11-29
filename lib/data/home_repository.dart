import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import 'session.dart';

class HomeDaily {
  final int? waterMl, sleepMinutes, heartRate, caloriesBurned;
  final int waterTargetMl, workoutTargetMinutes;
  const HomeDaily({
    this.waterMl,
    this.sleepMinutes,
    this.heartRate,
    this.caloriesBurned,
    this.waterTargetMl = 2000,
    this.workoutTargetMinutes = 30,
  });
  factory HomeDaily.fromJson(Map<String, dynamic> j) => HomeDaily(
    waterMl: (j['water_ml'] as num?)?.toInt(),
    sleepMinutes: (j['sleep_minutes'] as num?)?.toInt(),
    heartRate: (j['heart_rate'] as num?)?.toInt(),
    caloriesBurned: (j['calories_burned'] as num?)?.toInt(),
    waterTargetMl: (j['water_target_ml'] as num?)?.toInt() ?? 2000,
    workoutTargetMinutes: (j['workout_target_minutes'] as num?)?.toInt() ?? 30,
  );
  Map<String, dynamic> toJson() => {
    'water_ml': waterMl,
    'sleep_minutes': sleepMinutes,
    'heart_rate': heartRate,
    'calories_burned': caloriesBurned,
    'water_target_ml': waterTargetMl,
    'workout_target_minutes': workoutTargetMinutes,
  };
}

class HomeRepository {
  static String dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (Session.accessToken != null)
      'Authorization': 'Bearer ${Session.accessToken}',
  };
  static Future<HomeDaily> load(DateTime day) async {
    final uid = Session.userId;
    if (uid == null) return const HomeDaily();
    if (Session.isGuest) {
      final raw = (await SharedPreferences.getInstance()).getString(
        'home:$uid:${dayKey(day)}',
      );
      return raw == null
          ? const HomeDaily()
          : HomeDaily.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    final response = await http
        .get(
          Uri.parse('$apiBaseUrl/home-daily/${dayKey(day)}'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
    return HomeDaily.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<void> save(DateTime day, HomeDaily value) async {
    final uid = Session.userId;
    if (uid == null) throw StateError('Sign in required');
    if (Session.isGuest) {
      final saved = await (await SharedPreferences.getInstance()).setString(
        'home:$uid:${dayKey(day)}',
        jsonEncode(value.toJson()),
      );
      if (!saved) throw StateError('Could not save');
      return;
    }
    final response = await http
        .put(
          Uri.parse('$apiBaseUrl/home-daily/${dayKey(day)}'),
          headers: _headers,
          body: jsonEncode(value.toJson()),
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }
  }
}
