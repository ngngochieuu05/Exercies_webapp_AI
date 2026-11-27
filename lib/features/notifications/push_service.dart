import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../data/api_service.dart';
import '../../data/user_profile.dart';

/// Handler nền (isolate riêng). Tin có `notification` được hệ thống tự hiển thị.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class PushService {
  /// Tăng mỗi khi người dùng bấm vào thông báo (main.dart lắng nghe để về tab Bài tập).
  static final tapped = ValueNotifier<int>(0);
  static final _local = FlutterLocalNotificationsPlugin();
  static const _channel = AndroidNotificationChannel(
    'daily_reminder',
    'Nhắc tập luyện',
    importance: Importance.high,
  );

  static Future<FlutterLocalNotificationsPlugin>? _localReady;

  /// Khởi tạo thông báo cục bộ một lần (dùng chung cho push và nhắc lịch); không cần Firebase.
  static Future<FlutterLocalNotificationsPlugin> local() => _localReady ??= _initLocal().catchError((Object e) {
        _localReady = null; // lỗi thì lần sau thử lại
        throw e;
      });

  static Future<FlutterLocalNotificationsPlugin> _initLocal() async {
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (_) => tapped.value++,
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    return _local;
  }

  /// Chịu lỗi: nếu chưa có google-services.json thì Firebase.initializeApp ném lỗi và app vẫn chạy.
  static Future<void> init() async {
    try {
      await local();
    } catch (e) {
      debugPrint('Không khởi tạo được thông báo cục bộ: $e');
    }
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Firebase chưa được cấu hình, bỏ qua push: $e');
      return;
    }
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

      final fm = FirebaseMessaging.instance;
      await fm.requestPermission(); // Android 13+: POST_NOTIFICATIONS
      if (ProfileStore.profile.value.notifications) await fm.subscribeToTopic('daily_reminder');

      FirebaseMessaging.onMessage.listen((m) {
        final n = m.notification;
        if (n == null) return;
        _local.show(
          id: m.hashCode,
          title: n.title,
          body: n.body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _channel.id,
              _channel.name,
              importance: Importance.high,
            ),
          ),
        );
      });
      FirebaseMessaging.onMessageOpenedApp.listen((_) => tapped.value++);
      if (await fm.getInitialMessage() != null) tapped.value++;

      // Backend gửi bằng token FCM kinh điển, nên vẫn dùng API cũ (đã deprecated).
      // ignore: deprecated_member_use
      fm.onTokenRefresh.listen(_register);
      // ignore: deprecated_member_use
      final token = await fm.getToken();
      if (token != null) await _register(token);
    } catch (e) {
      debugPrint('Lỗi khởi tạo push: $e');
    }
  }

  /// Bật/tắt nhắc tập (topic FCM). Chưa cấu hình Firebase thì chỉ lưu lựa chọn, không lỗi.
  static Future<void> setEnabled(bool on) async {
    try {
      final fm = FirebaseMessaging.instance;
      on ? await fm.subscribeToTopic('daily_reminder') : await fm.unsubscribeFromTopic('daily_reminder');
    } catch (e) {
      debugPrint('Đổi đăng ký thông báo thất bại: $e');
    }
  }

  static Future<void> _register(String token) async {
    try {
      await ApiService.registerDevice(token);
    } catch (e) {
      debugPrint('Đăng ký thiết bị thất bại: $e');
    }
  }
}
