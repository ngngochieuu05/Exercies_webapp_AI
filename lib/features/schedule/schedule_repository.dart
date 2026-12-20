import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScheduleItem {
  final String id, exerciseId, exerciseName;
  final String difficulty; // 'easy' | 'medium' | 'hard'
  final DateTime at;
  final int sets, reps;
  final bool done, remind; // remind: có thông báo nhắc lúc [at]

  const ScheduleItem({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.at,
    this.sets = 3,
    this.reps = 12,
    this.difficulty = 'easy',
    this.done = false,
    this.remind = false,
  });

  ScheduleItem copyWith({bool? done, bool? remind}) => ScheduleItem(
        id: id,
        exerciseId: exerciseId,
        exerciseName: exerciseName,
        at: at,
        sets: sets,
        reps: reps,
        difficulty: difficulty,
        done: done ?? this.done,
        remind: remind ?? this.remind,
      );

  factory ScheduleItem.fromJson(Map<String, dynamic> j) => ScheduleItem(
        id: '${j['id']}',
        exerciseId: '${j['exercise_id']}',
        exerciseName: '${j['exercise_name']}',
        at: DateTime.parse('${j['at']}'),
        sets: (j['sets'] as num?)?.toInt() ?? 3,
        reps: (j['reps'] as num?)?.toInt() ?? 12,
        difficulty: '${j['difficulty'] ?? 'easy'}',
        done: j['done'] == true,
        remind: j['remind'] == true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'exercise_id': exerciseId,
        'exercise_name': exerciseName,
        'at': at.toIso8601String(),
        'sets': sets,
        'reps': reps,
        'difficulty': difficulty,
        'done': done,
        'remind': remind,
      };
}

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Lưu lịch tập cục bộ (JSON trong shared_preferences). Đổi sang backend: giữ nguyên các hàm công khai.
class ScheduleRepository {
  static const _key = 'schedule_items';
  static final changed = ValueNotifier<int>(0);

  Future<List<ScheduleItem>> all() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return [];
    try {
      return [for (final j in jsonDecode(raw) as List) ScheduleItem.fromJson(j as Map<String, dynamic>)];
    } catch (_) {
      return []; // dữ liệu hỏng: bắt đầu lại thay vì làm sập màn hình
    }
  }

  Future<List<ScheduleItem>> forDay(DateTime day) async =>
      [for (final i in await all()) if (sameDay(i.at, day)) i]..sort((a, b) => a.at.compareTo(b.at));

  Future<void> _save(List<ScheduleItem> l) async {
    final saved = await (await SharedPreferences.getInstance())
        .setString(_key, jsonEncode([for (final i in l) i.toJson()]));
    if (!saved) throw StateError('Could not save workout schedule');
    changed.value++;
  }

  Future<void> add(ScheduleItem item) async => _save([...await all(), item]);

  /// Thay mục cùng id (sửa lịch).
  Future<void> update(ScheduleItem item) async =>
      _save([for (final i in await all()) i.id == item.id ? item : i]);

  Future<void> toggleDone(String id) async =>
      _save([for (final i in await all()) i.id == id ? i.copyWith(done: !i.done) : i]);

  Future<void> remove(String id) async => _save([for (final i in await all()) if (i.id != id) i]);
}
