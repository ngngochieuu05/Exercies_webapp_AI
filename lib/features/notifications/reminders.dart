import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'push_service.dart';

/// Nhắc giờ bằng thông báo cục bộ (giờ ngủ, báo thức, bữa ăn, lịch tập). Lỗi (chưa cấp quyền,
/// nền tảng không hỗ trợ, test) chỉ ghi log: dữ liệu vẫn được lưu, chỉ không có thông báo.
class Reminders {
  // shortcut: lên lịch theo UTC (không cần plugin múi giờ); lặp hằng ngày/tuần lệch 1 giờ khi đổi giờ mùa hè,
  // VN không có DST. Cần chính xác ở vùng có DST thì thêm flutter_timezone.
  static tz.TZDateTime _utc(DateTime local) => tz.TZDateTime.from(local, tz.UTC);

  static NotificationDetails _details(bool vibrate) => NotificationDetails(
        android: AndroidNotificationDetails(
          vibrate ? 'activity_reminder' : 'activity_reminder_quiet',
          vibrate ? 'Nhắc lịch' : 'Nhắc lịch (im lặng)',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: vibrate,
        ),
      );

  static Future<FlutterLocalNotificationsPlugin?> _plugin() async {
    try {
      final p = await PushService.local();
      await p
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      return p;
    } catch (e) {
      debugPrint('Thông báo cục bộ không dùng được: $e');
      return null;
    }
  }

  /// Một lần vào [at] (bỏ qua nếu đã qua).
  static Future<void> once(int id, String title, String body, DateTime at, {bool vibrate = true}) async {
    if (!at.isAfter(DateTime.now())) return;
    await _schedule(id, title, body, at, vibrate, null);
  }

  /// Lặp hằng tuần vào thứ/giờ của [first].
  static Future<void> weekly(int id, String title, String body, DateTime first, {bool vibrate = true}) =>
      _schedule(id, title, body, first, vibrate, DateTimeComponents.dayOfWeekAndTime);

  static Future<void> _schedule(
      int id, String title, String body, DateTime at, bool vibrate, DateTimeComponents? repeat) async {
    final p = await _plugin();
    try {
      await p?.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: _utc(at),
        notificationDetails: _details(vibrate),
        // shortcut: không xin quyền báo thức chính xác, Android có thể trễ vài phút; cần đúng giây thì dùng exactAllowWhileIdle.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: repeat,
      );
    } catch (e) {
      debugPrint('Không đặt được nhắc $id: $e');
    }
  }

  static Future<void> cancel(Iterable<int> ids) async {
    final p = await _plugin();
    for (final id in ids) {
      try {
        await p?.cancel(id: id);
      } catch (_) {}
    }
  }

  /// Id ổn định từ chuỗi id dữ liệu, mỗi loại một dải riêng ([range] 0..20), chừa 20 chỗ cho mỗi mục.
  static int idFor(String key, int range) =>
      range * 10000000 + ((int.tryParse(key) ?? key.hashCode) % 500000).abs() * 20;
}
