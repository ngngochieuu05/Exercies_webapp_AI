import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/locale_mode.dart';

/// Một dòng của GET /workouts.
class WorkoutLog {
  final String id, exerciseId;
  final int reps, sets, durationSec;
  final DateTime? completedAt;

  WorkoutLog.fromJson(Map<String, dynamic> j)
      : id = '${j['id'] ?? ''}',
        exerciseId = '${j['exercise_id'] ?? ''}',
        reps = (j['reps'] as num?)?.toInt() ?? 0,
        sets = (j['sets'] as num?)?.toInt() ?? 0,
        durationSec = (j['duration_sec'] as num?)?.toInt() ?? 0,
        completedAt = DateTime.tryParse('${j['completed_at']}')?.toLocal();

  /// Tổng rep = reps * sets (reps là số rep mỗi set).
  int get totalReps => reps * (sets < 1 ? 1 : sets);
}

/// exercise_id -> tên theo ngôn ngữ hiện tại (vi: name_vi nếu có, rơi về name), đọc từ exercises.json.
Future<Map<String, String>> loadExerciseNames() async {
  final list = jsonDecode(await rootBundle.loadString('assets/data/exercises.json')) as List;
  return {
    for (final e in list)
      '${e['id']}': (appLang == 'vi' && ((e['name_vi'] as String?)?.trim().isNotEmpty ?? false)) ? e['name_vi'] : '${e['name']}'
  };
}
