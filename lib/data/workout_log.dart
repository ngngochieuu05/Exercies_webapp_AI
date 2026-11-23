import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/locale_mode.dart';
import '../l10n/app_localizations.dart';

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

/// Log có thời điểm hoàn thành, mới nhất trước (log thiếu completedAt bị bỏ).
List<WorkoutLog> newestFirst(List<WorkoutLog> l) =>
    [for (final e in l) if (e.completedAt != null) e]..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

int _dayNo(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

/// Tổng rep mỗi ngày trong [days] ngày gần nhất; phần tử cuối = hôm nay.
List<int> dailyReps(List<WorkoutLog> logs, DateTime now, {int days = 7}) {
  final out = List.filled(days, 0);
  for (final e in logs) {
    final t = e.completedAt;
    if (t == null) continue;
    final i = days - 1 - (_dayNo(now) - _dayNo(t));
    if (i >= 0 && i < days) out[i] += e.totalReps;
  }
  return out;
}

/// 'vừa xong' / 'x phút|giờ|ngày trước'.
String agoText(AppLocalizations l, DateTime t, DateTime now) {
  final m = now.difference(t).inMinutes;
  if (m < 1) return l.actAgoNow;
  if (m < 60) return l.actAgoMin(m);
  if (m < 1440) return l.actAgoHour(m ~/ 60);
  return l.actAgoDay(m ~/ 1440);
}
