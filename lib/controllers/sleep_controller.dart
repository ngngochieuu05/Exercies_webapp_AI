import 'package:flutter/foundation.dart';

import '../features/notifications/reminders.dart';
import '../l10n/app_localizations.dart';
import '../models/activity_store.dart';

/// Cổng đặt/hủy thông báo giờ ngủ (tách ra để test không cần plugin).
abstract class SleepReminderGateway {
  int idFor(String key, int range);
  Future<void> cancel(Iterable<int> ids);
  Future<void> once(int id, String title, String body, DateTime at, {bool vibrate = true});
  Future<void> weekly(int id, String title, String body, DateTime first, {bool vibrate = true});
}

class _PushReminderGateway implements SleepReminderGateway {
  const _PushReminderGateway();
  @override
  int idFor(String key, int range) => Reminders.idFor(key, range);
  @override
  Future<void> cancel(Iterable<int> ids) => Reminders.cancel(ids);
  @override
  Future<void> once(int id, String title, String body, DateTime at, {bool vibrate = true}) =>
      Reminders.once(id, title, body, at, vibrate: vibrate);
  @override
  Future<void> weekly(int id, String title, String body, DateTime first, {bool vibrate = true}) =>
      Reminders.weekly(id, title, body, first, vibrate: vibrate);
}

/// Controller (MVC) cho các trang theo dõi giấc ngủ: giữ trạng thái lịch ngủ,
/// nhật ký giấc ngủ, đồng bộ thông báo và phân biệt khách/đã đăng nhập (qua SleepStore).
class SleepController extends ChangeNotifier {
  SleepController({SleepReminderGateway? reminders})
      : _reminders = reminders ?? const _PushReminderGateway() {
    SleepStore.alarms.addListener(_changed);
    SleepStore.entries.addListener(_changed);
    SleepStore.error.addListener(_changed);
  }

  final SleepReminderGateway _reminders;

  /// Thời gian ngủ khuyến nghị (8h30) để tính % đêm nay.
  static const idealSleepMinutes = 510;

  /// Ngày hiện tại (đã cắt giờ), dùng cho biểu đồ tuần.
  DateTime get today => dayOf(DateTime.now());

  List<SleepAlarm> get alarms => SleepStore.alarms.value;
  List<SleepEntry> get entries => SleepStore.entries.value;
  String? get error => SleepStore.error.value;

  /// Số phút ngủ 7 ngày gần nhất (cũ -> mới); ngày chưa ghi = null.
  List<int?> get week => SleepStore.lastWeek(entries, today);
  bool get hasData => week.any((m) => m != null);
  int? get lastNight => week.last;

  void _changed() => notifyListeners();

  Future<void> load() => SleepStore.load();

  static int _bedKey(SleepAlarm a) => a.bedHour * 60 + a.bedMinute;

  /// Các lịch áp dụng vào [day], sắp theo giờ đi ngủ.
  List<SleepAlarm> alarmsOn(DateTime day) =>
      [for (final a in alarms) if (a.appliesOn(day)) a]..sort((a, b) => _bedKey(a).compareTo(_bedKey(b)));

  /// Lịch đang bật sớm nhất áp dụng vào [day] (cho thẻ "đêm nay").
  SleepAlarm? tonight(DateTime day) =>
      ([for (final a in alarms) if (a.enabled && a.appliesOn(day)) a]
            ..sort((a, b) => _bedKey(a).compareTo(_bedKey(b))))
          .firstOrNull;

  /// Phút ngủ từ giờ đi ngủ đến giờ thức (qua nửa đêm vẫn đúng).
  static int sleepDuration(int bedHour, int bedMinute, int wakeHour, int wakeMinute) =>
      ((wakeHour * 60 + wakeMinute) - (bedHour * 60 + bedMinute)) % 1440;

  /// Ghi giấc ngủ đêm qua. Trả false nếu lưu thất bại.
  Future<bool> logSleep(int bedHour, int bedMinute, int wakeHour, int wakeMinute) async {
    final min = sleepDuration(bedHour, bedMinute, wakeHour, wakeMinute);
    try {
      await SleepStore.logSleep(SleepEntry(today, min));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Lưu (thêm/sửa) lịch rồi đặt lại thông báo. Trả false nếu thất bại.
  Future<bool> saveAlarm(SleepAlarm a, AppLocalizations l) async {
    try {
      await SleepStore.saveAlarm(a);
      await syncReminders(a, l);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> setEnabled(SleepAlarm a, bool on, AppLocalizations l) =>
      saveAlarm(a.copyWith(enabled: on), l);

  Future<bool> deleteAlarm(SleepAlarm a, AppLocalizations l) async {
    try {
      await SleepStore.removeAlarm(a.id);
      await syncReminders(a.copyWith(enabled: false), l);
      return true;
    } catch (_) {
      return false;
    }
  }

  static String hhmm(int h, int m) => '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

  /// Hủy rồi đặt lại thông báo giờ ngủ/báo thức của [a] (tắt hoặc tài khoản đồng bộ máy chủ thì chỉ hủy).
  Future<void> syncReminders(SleepAlarm a, AppLocalizations l) async {
    final base = _reminders.idFor(a.id, 1);
    await _reminders.cancel([for (var i = 0; i < 16; i++) base + i]);
    if (!a.enabled || SleepStore.remote) return;
    final now = DateTime.now();
    final bedBody = l.kitActBedtimeBody(hhmm(a.wakeHour, a.wakeMinute));
    if (a.days.isEmpty) {
      await _reminders.once(base, l.kitSleepBedtime, bedBody, a.nextBedtime(now), vibrate: a.vibrate);
      await _reminders.once(base + 1, l.kitSleepAlarm, l.kitActWakeBody, a.nextWake(now), vibrate: a.vibrate);
      return;
    }
    for (final d in a.days) {
      final bed = SleepAlarm(id: a.id, bedHour: a.bedHour, bedMinute: a.bedMinute, days: [d]).nextBedtime(now);
      await _reminders.weekly(base + d * 2, l.kitSleepBedtime, bedBody, bed, vibrate: a.vibrate);
      await _reminders.weekly(base + d * 2 + 1, l.kitSleepAlarm, l.kitActWakeBody,
          bed.add(Duration(minutes: a.sleepMinutes)), vibrate: a.vibrate);
    }
  }

  @override
  void dispose() {
    SleepStore.alarms.removeListener(_changed);
    SleepStore.entries.removeListener(_changed);
    SleepStore.error.removeListener(_changed);
    super.dispose();
  }
}
