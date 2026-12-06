import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../core/locale_mode.dart';
import 'exercise.dart';
import 'notification_item.dart';
import 'session.dart';
import 'workout_log.dart';

class ApiService {
  static final workoutsChanged = ValueNotifier<int>(0);

  /// Header chung; có token Supabase thì gửi kèm để backend lấy user id từ token.
  static Map<String, String> get _h {
    final t = Session.accessToken;
    return {'Content-Type': 'application/json; charset=utf-8', if (t != null) 'Authorization': 'Bearer $t'};
  }

  /// user id gửi cho backend (khách: guest-...; tài khoản: backend dùng `sub` trong token).
  static String get _uid => Session.userId ?? 'local';

  static Future<dynamic> _get(String path) async {
    final r = await http.get(Uri.parse('$apiBaseUrl$path'), headers: _h).timeout(const Duration(seconds: 15));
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
      _post('/devices/register', {'fcm_token': token, 'platform': 'android', 'user_id': Session.userId});

  static Future<void> postWorkout(String exerciseId, {int reps = 12, int sets = 3, int durationSec = 0}) async {
    await _post('/workouts', {'user_id': _uid, 'exercise_id': exerciseId, 'reps': reps, 'sets': sets, 'duration_sec': durationSec});
    workoutsChanged.value++;
  }

  /// Lịch sử tập của một user_id (backend bắt buộc tham số này).
  static Future<List<WorkoutLog>> getWorkouts() async => [
        for (final e in await _get('/workouts?user_id=${Uri.encodeQueryComponent(_uid)}') as List)
          WorkoutLog.fromJson(e as Map<String, dynamic>)
      ];

  /// Sao lưu hồ sơ (upsert theo user_id).
  static Future<void> putProfile(Map<String, dynamic> p) async {
    final r = await http
        .put(Uri.parse('$apiBaseUrl/profile'), headers: _h, body: jsonEncode({'user_id': _uid, ...p}))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode >= 300) throw Exception('HTTP ${r.statusCode}');
  }

  /// Hồ sơ trên server; null nếu chưa có (404).
  static Future<Map<String, dynamic>?> getProfile() async {
    final r = await http
        .get(Uri.parse('$apiBaseUrl/profile?user_id=${Uri.encodeQueryComponent(_uid)}'), headers: _h)
        .timeout(const Duration(seconds: 15));
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
  }

  /// Thông báo đã gửi (backend cũ có thể trả 404 -> ném lỗi, UI hiện trạng thái trống).
  static Future<List<NotificationItem>> getNotifications({int limit = 50}) async => [
        for (final e in await _get('/notifications?limit=$limit') as List) NotificationItem.fromJson(e as Map<String, dynamic>)
      ];
}
