import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../core/locale_mode.dart';
import 'exercise.dart';
import 'notification_item.dart';
import 'workout_log.dart';

class ApiService {
  static const _h = {'Content-Type': 'application/json; charset=utf-8'};

  static Future<dynamic> _get(String path) async {
    final r = await http.get(Uri.parse('$apiBaseUrl$path')).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  static Future<dynamic> _post(String path, Map body) async {
    final r = await http
        .post(Uri.parse('$apiBaseUrl$path'), headers: _h, body: jsonEncode(body))
        .timeout(const Duration(seconds: 30));
    if (r.statusCode >= 300) throw Exception('HTTP ${r.statusCode}');
    return r.body.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
  }

  static List<Exercise> parseExercises(List list) =>
      [for (final e in list) Exercise.fromJson(e as Map<String, dynamic>)];

  /// Đọc thẳng assets/data/exercises.json (đủ 1324 bài, có các trường `*_vi`).
  static Future<List<Exercise>> loadBundledExercises() async =>
      parseExercises(jsonDecode(await rootBundle.loadString('assets/data/exercises.json')) as List);

  /// Gọi API; nếu lỗi thì đọc assets/data/exercises.json. Thiếu cả file offline thì ném lỗi để UI hiện.
  static Future<List<Exercise>> getExercises({int page = 1, int limit = 50}) async {
    try {
      final j = await _get('/exercises?page=$page&limit=$limit');
      return parseExercises(j['data'] as List);
    } catch (_) {
      return parseExercises(jsonDecode(await rootBundle.loadString('assets/data/exercises.json')) as List);
    }
  }

  static Future<Map<String, dynamic>> getPoseRules() async => await _get('/pose-rules') as Map<String, dynamic>;

  static Future<List<String>> getDashboardMessages() async =>
      [for (final m in await _get('/a2ui/dashboard?lang=$appLang') as List) m is String ? m : jsonEncode(m)];

  /// Trả về (reply, a2ui_messages).
  static Future<(String, List<String>?)> sendChat(String message) async {
    final j = await _post('/chat', {'message': message, 'lang': appLang});
    final a = j['a2ui_messages'] as List?;
    return ('${j['reply']}', a?.map((e) => e is String ? e : jsonEncode(e)).toList());
  }

  static Future<void> registerDevice(String token) =>
      _post('/devices/register', {'fcm_token': token, 'platform': 'android'});

  static Future<void> postWorkout(String exerciseId, {int reps = 12, int sets = 3, int durationSec = 0}) =>
      _post('/workouts', {'user_id': 'local', 'exercise_id': exerciseId, 'reps': reps, 'sets': sets, 'duration_sec': durationSec});

  /// Lịch sử tập của một user_id (backend bắt buộc tham số này).
  static Future<List<WorkoutLog>> getWorkouts({String userId = 'local'}) async => [
        for (final e in await _get('/workouts?user_id=${Uri.encodeQueryComponent(userId)}') as List)
          WorkoutLog.fromJson(e as Map<String, dynamic>)
      ];

  /// Thông báo đã gửi (backend cũ có thể trả 404 -> ném lỗi, UI hiện trạng thái trống).
  static Future<List<NotificationItem>> getNotifications({int limit = 50}) async => [
        for (final e in await _get('/notifications?limit=$limit') as List) NotificationItem.fromJson(e as Map<String, dynamic>)
      ];
}
