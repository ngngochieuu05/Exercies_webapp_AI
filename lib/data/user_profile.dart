import 'dart:convert';

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

/// Hồ sơ người dùng (một người dùng cục bộ `local`). Nguồn chính là máy; server chỉ để sao lưu.
class UserProfile {
  final String name, gender, goal; // gender: male|female|other|''; goal: lose_fat|build_muscle|stay_fit|''
  final int? birthYear;
  final double? heightCm, weightKg;
  final bool notifications;
  final String? avatarPath; // ảnh đại diện trong thư mục documents của máy; chỉ lưu cục bộ

  const UserProfile({
    this.name = '',
    this.gender = '',
    this.goal = '',
    this.birthYear,
    this.heightCm,
    this.weightKg,
    this.notifications = true,
    this.avatarPath,
  });

  UserProfile copyWith({
    String? name,
    String? gender,
    String? goal,
    int? birthYear,
    double? heightCm,
    double? weightKg,
    bool? notifications,
    String? avatarPath,
  }) =>
      UserProfile(
        name: name ?? this.name,
        gender: gender ?? this.gender,
        goal: goal ?? this.goal,
        birthYear: birthYear ?? this.birthYear,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        notifications: notifications ?? this.notifications,
        avatarPath: avatarPath ?? this.avatarPath,
      );

  /// Đủ thông tin để vào app: số đo để tính BMI, năm sinh và mục tiêu.
  bool get isComplete => heightCm != null && weightKg != null && birthYear != null && goal.isNotEmpty;

  int? ageAt(DateTime now) => birthYear == null ? null : now.year - birthYear!;

  /// BMI = kg / m^2; null nếu thiếu số đo.
  double? get bmi => (heightCm == null || weightKg == null || heightCm! <= 0) ? null : weightKg! / ((heightCm! / 100) * (heightCm! / 100));

  Map<String, dynamic> toJson() => {
        'display_name': name,
        'gender': gender,
        'goal': goal,
        'birth_year': birthYear,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'notifications_enabled': notifications,
      };

  /// Bản lưu trên máy: thêm avatar_path (không gửi lên backend).
  Map<String, dynamic> toLocalJson() => {...toJson(), 'avatar_path': avatarPath};

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: '${j['display_name'] ?? ''}',
        gender: '${j['gender'] ?? ''}',
        goal: '${j['goal'] ?? ''}',
        birthYear: (j['birth_year'] as num?)?.toInt(),
        heightCm: (j['height_cm'] as num?)?.toDouble(),
        weightKg: (j['weight_kg'] as num?)?.toDouble(),
        notifications: j['notifications_enabled'] as bool? ?? true,
        avatarPath: j['avatar_path'] as String?,
      );
}

/// Hồ sơ của user hiện tại trong ValueNotifier (UI nghe). Lưu shared_preferences theo từng user id,
/// sao lưu lên backend nếu có thể; user đăng nhập trên máy mới thì tải hồ sơ từ server về.
class ProfileStore {
  static const _prefix = 'user_profile:';
  static final profile = ValueNotifier<UserProfile>(const UserProfile());
  static String? _uid;

  static Future<void> load(String? uid) async {
    _uid = uid;
    var p = const UserProfile();
    if (uid != null) {
      try {
        final s = (await SharedPreferences.getInstance()).getString('$_prefix$uid');
        if (s != null) p = UserProfile.fromJson(jsonDecode(s) as Map<String, dynamic>);
      } catch (_) {} // hỏng/không đọc được thì giữ mặc định
      if (!p.isComplete && !uid.startsWith('guest-')) {
        try {
          final remote = await ApiService.getProfile();
          if (remote != null && _uid == uid) {
            p = UserProfile.fromJson(remote);
            await _writeLocal(uid, p);
          }
        } catch (e) {
          debugPrint('Không tải được hồ sơ từ server: $e');
        }
      }
    }
    if (_uid == uid) profile.value = p;
  }

  static Future<void> _writeLocal(String uid, UserProfile p) async {
    try {
      await (await SharedPreferences.getInstance()).setString('$_prefix$uid', jsonEncode(p.toLocalJson()));
    } catch (_) {}
  }

  static Future<void> save(UserProfile p) async {
    final uid = _uid;
    profile.value = p;
    if (uid == null) return;
    await _writeLocal(uid, p);
    if (uid.startsWith('guest-')) return;
    // Sao lưu chạy nền: không bắt UI chờ mạng (server chậm/tắt vẫn dùng được bản cục bộ).
    ApiService.putProfile(p.toJson()).catchError((Object e) {
      debugPrint('Sao lưu hồ sơ lên server thất bại (giữ bản cục bộ): $e');
    });
  }

  /// Xóa hồ sơ của user hiện tại trên máy (không xóa trên server).
  static Future<void> clear() async {
    final avatar = profile.value.avatarPath;
    if (avatar != null) File(avatar).delete().ignore();
    profile.value = const UserProfile();
    final uid = _uid;
    if (uid == null) return;
    try {
      await (await SharedPreferences.getInstance()).remove('$_prefix$uid');
    } catch (_) {}
  }
}
