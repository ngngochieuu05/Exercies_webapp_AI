import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session.dart';
import 'backend_data.dart';

/// Khóa shared_preferences theo user hiện tại (chưa đăng nhập -> 'local').
String _key(String name) => '$name:${Session.userId ?? 'local'}';

Future<List<Map<String, dynamic>>> _readList(String name) async {
  try {
    final s = (await SharedPreferences.getInstance()).getString(_key(name));
    if (s == null) return [];
    return [for (final j in jsonDecode(s) as List) Map<String, dynamic>.from(j as Map)];
  } catch (_) {
    return []; // dữ liệu hỏng: bắt đầu lại thay vì làm sập màn hình
  }
}

Future<void> _writeList(String name, List<Map<String, dynamic>> l) async {
  try {
    await (await SharedPreferences.getInstance()).setString(_key(name), jsonEncode(l));
  } catch (_) {}
}

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

// ---------------------------------------------------------------- Giấc ngủ

/// Lịch ngủ: giờ đi ngủ + số phút ngủ -> giờ báo thức. [days]: thứ trong tuần (1=T2..7=CN), rỗng = một lần.
class SleepAlarm {
  final String id;
  final int bedHour, bedMinute, sleepMinutes;
  final List<int> days;
  final bool vibrate, enabled;
  final DateTime? onceDate;

  const SleepAlarm({
    required this.id,
    this.bedHour = 22,
    this.bedMinute = 0,
    this.sleepMinutes = 480,
    this.days = const [1, 2, 3, 4, 5, 6, 7],
    this.vibrate = true,
    this.enabled = true,
    this.onceDate,
  });

  int get wakeHour => (bedHour * 60 + bedMinute + sleepMinutes) ~/ 60 % 24;
  int get wakeMinute => (bedMinute + sleepMinutes) % 60;

  /// Áp dụng cho đêm bắt đầu ngày [d]? Lịch một lần (days rỗng) coi như áp dụng mọi ngày cho tới khi tắt.
  bool appliesOn(DateTime d) => days.isEmpty ? onceDate == null || dayOf(d) == dayOf(onceDate!) : days.contains(d.weekday);

  /// Lần kế tiếp (>= now) của giờ [h]:[m] vào một ngày lịch áp dụng.
  DateTime nextAt(int h, int m, DateTime now) {
    for (var i = 0; i < 8; i++) {
      final d = DateTime(now.year, now.month, now.day + i, h, m);
      if (!d.isBefore(now) && appliesOn(d)) return d;
    }
    return DateTime(now.year, now.month, now.day + 1, h, m);
  }

  DateTime nextBedtime(DateTime now) => days.isEmpty && onceDate != null
      ? DateTime(onceDate!.year, onceDate!.month, onceDate!.day, bedHour, bedMinute)
      : nextAt(bedHour, bedMinute, now);
  DateTime nextWake(DateTime now) => nextBedtime(now).add(Duration(minutes: sleepMinutes));

  SleepAlarm copyWith({int? bedHour, int? bedMinute, int? sleepMinutes, List<int>? days, bool? vibrate, bool? enabled, DateTime? onceDate}) =>
      SleepAlarm(
        id: id,
        onceDate: onceDate ?? this.onceDate,
        bedHour: bedHour ?? this.bedHour,
        bedMinute: bedMinute ?? this.bedMinute,
        sleepMinutes: sleepMinutes ?? this.sleepMinutes,
        days: days ?? this.days,
        vibrate: vibrate ?? this.vibrate,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'once_date': onceDate == null ? null : dayOf(onceDate!).toIso8601String().substring(0, 10),
        'utc_offset_min': DateTime.now().timeZoneOffset.inMinutes,
        'bed_h': bedHour,
        'bed_m': bedMinute,
        'sleep_min': sleepMinutes,
        'days': days,
        'vibrate': vibrate,
        'enabled': enabled,
      };

  factory SleepAlarm.fromJson(Map<String, dynamic> j) => SleepAlarm(
        id: '${j['id']}',
        onceDate: DateTime.tryParse('${j['once_date']}'),
        bedHour: (j['bed_h'] as num?)?.toInt() ?? 22,
        bedMinute: (j['bed_m'] as num?)?.toInt() ?? 0,
        sleepMinutes: (j['sleep_min'] as num?)?.toInt() ?? 480,
        days: [for (final d in (j['days'] as List? ?? const [])) (d as num).toInt()],
        vibrate: j['vibrate'] != false,
        enabled: j['enabled'] != false,
      );
}

/// Một đêm ngủ đã ghi: [date] là ngày thức dậy.
class SleepEntry {
  final DateTime date;
  final int minutes;
  const SleepEntry(this.date, this.minutes);

  Map<String, dynamic> toJson() => {'date': dayOf(date).toIso8601String(), 'min': minutes};
  factory SleepEntry.fromJson(Map<String, dynamic> j) =>
      SleepEntry(DateTime.parse('${j['date']}'), (j['min'] as num).toInt());
}

class SleepStore {
  static final alarms = ValueNotifier<List<SleepAlarm>>(const []);
  static final error = ValueNotifier<String?>(null);
  static bool get remote => Session.configured && !Session.isGuest && Session.accessToken != null;
  static final entries = ValueNotifier<List<SleepEntry>>(const []);

  static Future<void> load() async {
    alarms.value = [for (final j in await _readList('sleep_alarms')) SleepAlarm.fromJson(j)];
    entries.value = [for (final j in await _readList('sleep_entries')) SleepEntry.fromJson(j)];
    if (remote) {
      final uid = Session.userId!;
      try {
        final a = await BackendData.list('/data/sleep-alarms');
        final e = await BackendData.list('/data/sleep-entries');
        if (Session.userId != uid) return;
        alarms.value = [for (final j in a) SleepAlarm.fromJson(Map<String, dynamic>.from(j as Map))];
        entries.value = [for (final j in e) SleepEntry.fromJson(Map<String, dynamic>.from(j as Map))];
        error.value = null;
      } catch (_) { error.value = 'Không tải được dữ liệu giấc ngủ từ máy chủ.'; }
    }
  }

  /// Thêm mới hoặc thay alarm cùng id.
  static Future<void> saveAlarm(SleepAlarm a) async {
    if (remote) await BackendData.put('/data/sleep-alarms/${Uri.encodeComponent(a.id)}', a.toJson());
    final l = [for (final x in alarms.value) if (x.id != a.id) x, a];
    alarms.value = l;
    await _writeList('sleep_alarms', [for (final x in l) x.toJson()]);
  }

  static Future<void> removeAlarm(String id) async {
    if (remote) await BackendData.delete('/data/sleep-alarms/${Uri.encodeComponent(id)}');
    final l = [for (final x in alarms.value) if (x.id != id) x];
    alarms.value = l;
    await _writeList('sleep_alarms', [for (final x in l) x.toJson()]);
  }

  /// Ghi một đêm ngủ; cùng ngày thì ghi đè.
  static Future<void> logSleep(SleepEntry e) async {
    if (e.minutes <= 0 || e.minutes >= 1440) throw ArgumentError('Invalid sleep duration');
    if (remote) await BackendData.put('/data/sleep-entries/${e.date.toIso8601String().substring(0, 10)}', {'date': e.date.toIso8601String().substring(0, 10), 'min': e.minutes});
    final l = [for (final x in entries.value) if (dayOf(x.date) != dayOf(e.date)) x, e]
      ..sort((a, b) => a.date.compareTo(b.date));
    entries.value = l;
    await _writeList('sleep_entries', [for (final x in l) x.toJson()]);
  }

  /// Số phút ngủ của 7 ngày gần nhất (cũ -> mới, ngày cuối là [today]); ngày không có dữ liệu = null.
  static List<int?> lastWeek(List<SleepEntry> l, DateTime today) => [
        for (var i = 6; i >= 0; i--)
          () {
            final d = dayOf(today).subtract(Duration(days: i));
            for (final e in l) {
              if (dayOf(e.date) == d) return e.minutes;
            }
            return null;
          }(),
      ];
}

// ---------------------------------------------------------------- Bữa ăn

const mealSlots = ['breakfast', 'lunch', 'snack', 'dinner'];

class MealEntry {
  final String id, name, image, slot;
  final DateTime at;
  final int kcal, protein, fat, carbs;
  final bool remind, completed;
  final int? foodId;
  final double? grams;

  const MealEntry({
    required this.id,
    required this.name,
    required this.image,
    required this.slot,
    required this.at,
    this.kcal = 0,
    this.protein = 0,
    this.fat = 0,
    this.carbs = 0,
    this.remind = false,
    this.completed = false,
    this.foodId, this.grams,
  });

  MealEntry copyWith({DateTime? at, bool? remind, bool? completed}) => MealEntry(
        id: id,
        foodId: foodId, grams: grams,
        name: name,
        image: image,
        slot: slot,
        at: at ?? this.at,
        kcal: kcal,
        protein: protein,
        fat: fat,
        carbs: carbs,
        remind: remind ?? this.remind,
        completed: completed ?? this.completed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'food_id': foodId, 'grams': grams,
        'name': name,
        'image': image,
        'slot': slot,
        'at': at.toIso8601String(),
        'kcal': kcal,
        'protein': protein,
        'fat': fat,
        'carbs': carbs,
        'remind': remind,
        'completed': completed,
      };

  factory MealEntry.fromJson(Map<String, dynamic> j) => MealEntry(
        id: '${j['id']}',
        foodId: (j['food_id'] as num?)?.toInt(), grams: (j['grams'] as num?)?.toDouble(),
        name: '${j['name']}',
        image: '${j['image']}',
        slot: '${j['slot']}',
        at: DateTime.parse('${j['at']}').toLocal(),
        kcal: (j['kcal'] as num?)?.toInt() ?? 0,
        protein: (j['protein'] as num?)?.toInt() ?? 0,
        fat: (j['fat'] as num?)?.toInt() ?? 0,
        carbs: (j['carbs'] as num?)?.toInt() ?? 0,
        remind: j['remind'] == true,
        completed: j['completed'] == true,
      );
}

/// Tổng dinh dưỡng của một nhóm món.
class MealTotals {
  final int kcal, protein, fat, carbs;
  const MealTotals(this.kcal, this.protein, this.fat, this.carbs);
  factory MealTotals.of(Iterable<MealEntry> l) => MealTotals(
        l.fold(0, (s, e) => s + e.kcal),
        l.fold(0, (s, e) => s + e.protein),
        l.fold(0, (s, e) => s + e.fat),
        l.fold(0, (s, e) => s + e.carbs),
      );
}

class MealStore {
  // shortcut: mục tiêu ngày cố định cho người lớn, chưa tính theo hồ sơ; đổi khi có công thức TDEE.
  static const target = MealTotals(2000, 60, 70, 260);
  static final meals = ValueNotifier<List<MealEntry>>(const []);

  static final error = ValueNotifier<String?>(null);
  static String? _owner;
  static bool get _remote => Session.configured && !Session.isGuest && Session.userId != null;

  static Future<void> load() async {
    final uid = Session.userId;
    if (_owner != uid) { meals.value = []; _owner = uid; }
    error.value = null;
    try {
      final rows = _remote
          ? await BackendData.list('/data/meals')
          : await _readList('meal_entries');
      if (Session.userId == uid) meals.value = [for (final j in rows) MealEntry.fromJson(j)];
    } catch (_) {
      if (Session.userId == uid) error.value = 'Không tải được bữa ăn từ máy chủ. Hãy thử lại.';
    }
  }

  static Future<void> save(MealEntry e) async {
    final uid = Session.userId;
    if (_remote) {
      await BackendData.put('/data/meals/${Uri.encodeComponent(e.id)}', {...e.toJson(), 'at': e.at.toUtc().toIso8601String()});
    }
    if (Session.userId != uid) return;
    final l = [for (final x in meals.value) if (x.id != e.id) x, e];
    if (!_remote) await _writeList('meal_entries', [for (final x in l) x.toJson()]);
    meals.value = l;
  }

  static Future<void> remove(String id) async {
    final uid = Session.userId;
    if (_remote) await BackendData.delete('/data/meals/${Uri.encodeComponent(id)}');
    if (Session.userId != uid) return;
    final l = [for (final x in meals.value) if (x.id != id) x];
    if (!_remote) await _writeList('meal_entries', [for (final x in l) x.toJson()]);
    meals.value = l;
  }

  static List<MealEntry> forDay(List<MealEntry> l, DateTime day, {String? slot}) =>
      [for (final e in l) if (dayOf(e.at) == dayOf(day) && (slot == null || e.slot == slot)) e]
        ..sort((a, b) => a.at.compareTo(b.at));

  /// kcal của [n] ngày gần nhất (cũ -> mới, ngày cuối là [today]).
  static List<int> kcalLastDays(List<MealEntry> l, DateTime today, int n) => [
        for (var i = n - 1; i >= 0; i--) MealTotals.of(forDay(l, dayOf(today).subtract(Duration(days: i)))).kcal,
      ];
}
