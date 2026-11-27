import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session.dart';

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

  const SleepAlarm({
    required this.id,
    this.bedHour = 22,
    this.bedMinute = 0,
    this.sleepMinutes = 480,
    this.days = const [1, 2, 3, 4, 5, 6, 7],
    this.vibrate = true,
    this.enabled = true,
  });

  int get wakeHour => (bedHour * 60 + bedMinute + sleepMinutes) ~/ 60 % 24;
  int get wakeMinute => (bedMinute + sleepMinutes) % 60;

  /// Áp dụng cho đêm bắt đầu ngày [d]? Lịch một lần (days rỗng) coi như áp dụng mọi ngày cho tới khi tắt.
  bool appliesOn(DateTime d) => days.isEmpty || days.contains(d.weekday);

  /// Lần kế tiếp (>= now) của giờ [h]:[m] vào một ngày lịch áp dụng.
  DateTime nextAt(int h, int m, DateTime now) {
    for (var i = 0; i < 8; i++) {
      final d = DateTime(now.year, now.month, now.day + i, h, m);
      if (!d.isBefore(now) && appliesOn(d)) return d;
    }
    return DateTime(now.year, now.month, now.day + 1, h, m);
  }

  DateTime nextBedtime(DateTime now) => nextAt(bedHour, bedMinute, now);
  DateTime nextWake(DateTime now) => nextBedtime(now).add(Duration(minutes: sleepMinutes));

  SleepAlarm copyWith({int? bedHour, int? bedMinute, int? sleepMinutes, List<int>? days, bool? vibrate, bool? enabled}) =>
      SleepAlarm(
        id: id,
        bedHour: bedHour ?? this.bedHour,
        bedMinute: bedMinute ?? this.bedMinute,
        sleepMinutes: sleepMinutes ?? this.sleepMinutes,
        days: days ?? this.days,
        vibrate: vibrate ?? this.vibrate,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'bed_h': bedHour,
        'bed_m': bedMinute,
        'sleep_min': sleepMinutes,
        'days': days,
        'vibrate': vibrate,
        'enabled': enabled,
      };

  factory SleepAlarm.fromJson(Map<String, dynamic> j) => SleepAlarm(
        id: '${j['id']}',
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
  static final entries = ValueNotifier<List<SleepEntry>>(const []);

  static Future<void> load() async {
    alarms.value = [for (final j in await _readList('sleep_alarms')) SleepAlarm.fromJson(j)];
    entries.value = [for (final j in await _readList('sleep_entries')) SleepEntry.fromJson(j)];
  }

  /// Thêm mới hoặc thay alarm cùng id.
  static Future<void> saveAlarm(SleepAlarm a) async {
    final l = [for (final x in alarms.value) if (x.id != a.id) x, a];
    alarms.value = l;
    await _writeList('sleep_alarms', [for (final x in l) x.toJson()]);
  }

  static Future<void> removeAlarm(String id) async {
    final l = [for (final x in alarms.value) if (x.id != id) x];
    alarms.value = l;
    await _writeList('sleep_alarms', [for (final x in l) x.toJson()]);
  }

  /// Ghi một đêm ngủ; cùng ngày thì ghi đè.
  static Future<void> logSleep(SleepEntry e) async {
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
  final bool remind;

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
  });

  MealEntry copyWith({DateTime? at, bool? remind}) => MealEntry(
        id: id,
        name: name,
        image: image,
        slot: slot,
        at: at ?? this.at,
        kcal: kcal,
        protein: protein,
        fat: fat,
        carbs: carbs,
        remind: remind ?? this.remind,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'image': image,
        'slot': slot,
        'at': at.toIso8601String(),
        'kcal': kcal,
        'protein': protein,
        'fat': fat,
        'carbs': carbs,
        'remind': remind,
      };

  factory MealEntry.fromJson(Map<String, dynamic> j) => MealEntry(
        id: '${j['id']}',
        name: '${j['name']}',
        image: '${j['image']}',
        slot: '${j['slot']}',
        at: DateTime.parse('${j['at']}'),
        kcal: (j['kcal'] as num?)?.toInt() ?? 0,
        protein: (j['protein'] as num?)?.toInt() ?? 0,
        fat: (j['fat'] as num?)?.toInt() ?? 0,
        carbs: (j['carbs'] as num?)?.toInt() ?? 0,
        remind: j['remind'] == true,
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

  static Future<void> load() async =>
      meals.value = [for (final j in await _readList('meal_entries')) MealEntry.fromJson(j)];

  static Future<void> _save(List<MealEntry> l) async {
    meals.value = l;
    await _writeList('meal_entries', [for (final x in l) x.toJson()]);
  }

  /// Thêm mới hoặc thay món cùng id.
  static Future<void> save(MealEntry e) => _save([for (final x in meals.value) if (x.id != e.id) x, e]);

  static Future<void> remove(String id) => _save([for (final x in meals.value) if (x.id != id) x]);

  static List<MealEntry> forDay(List<MealEntry> l, DateTime day, {String? slot}) =>
      [for (final e in l) if (dayOf(e.at) == dayOf(day) && (slot == null || e.slot == slot)) e]
        ..sort((a, b) => a.at.compareTo(b.at));

  /// kcal của [n] ngày gần nhất (cũ -> mới, ngày cuối là [today]).
  static List<int> kcalLastDays(List<MealEntry> l, DateTime today, int n) => [
        for (var i = n - 1; i >= 0; i--) MealTotals.of(forDay(l, dayOf(today).subtract(Duration(days: i)))).kcal,
      ];
}
