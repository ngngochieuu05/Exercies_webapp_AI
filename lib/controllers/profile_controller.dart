import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter/widgets.dart' show Locale;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/locale_mode.dart';
import '../core/theme_mode.dart';
import '../features/notifications/push_service.dart';
import '../models/api_service.dart';
import '../models/profile_extras.dart';
import '../models/session.dart';
import '../models/user_profile.dart';
import '../models/workout_log.dart';

/// Nguồn chọn ảnh đại diện (che image_picker khỏi view).
enum AvatarSource { gallery, camera }

/// Kết quả kiểm tra khi lưu hồ sơ.
enum ProfileSaveResult { ok, errHeight, errWeight, errYear }

/// Số ngày liên tiếp có tập, tính lùi từ hôm nay (hôm nay chưa tập thì tính từ hôm qua).
int currentStreak(List<WorkoutLog> logs, DateTime now) {
  int dayNo(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;
  final days = {for (final g in logs) if (g.completedAt != null) dayNo(g.completedAt!)};
  var d = dayNo(now);
  if (!days.contains(d)) d--;
  var n = 0;
  while (days.contains(d)) {
    n++;
    d--;
  }
  return n;
}

/// Controller cho các trang Profile: giữ trạng thái và logic, view chỉ hiển thị.
class ProfileController extends ChangeNotifier {
  ProfileController() {
    ProfileStore.profile.addListener(_changed);
    ProfileExtras.weeklyGoal.addListener(_changed);
    ProfileExtras.weights.addListener(_changed);
    _avatar = profile.avatarPath;
  }

  bool _disposed = false;

  void _changed() => _notify();
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    ProfileStore.profile.removeListener(_changed);
    ProfileExtras.weeklyGoal.removeListener(_changed);
    ProfileExtras.weights.removeListener(_changed);
    // Ảnh đã chép trong lần sửa này mà không được lưu thì xóa.
    for (final f in _picked) {
      if (f != profile.avatarPath) File(f).delete().ignore();
    }
    super.dispose();
  }

  // ------------------------------------------------------------ Phiên / tài khoản
  UserProfile get profile => ProfileStore.profile.value;
  bool get isGuest => Session.isGuest;
  bool get isAdmin => Session.isAdmin;
  String? get email => Session.email;

  Future<void> signOut() => Session.signOut();

  // ------------------------------------------------------------ Trang Hồ sơ
  int get weeklyGoal => ProfileExtras.weeklyGoal.value;
  int? _weekDone;
  bool _weekLoading = true;

  /// Số ngày có tập trong tuần này; null nếu tải lỗi.
  int? get weekDone => _weekDone;
  bool get weekLoading => _weekLoading;

  Future<void> loadHome() async {
    ProfileExtras.load();
    _weekLoading = true;
    _weekDone = await _weekDays();
    _weekLoading = false;
    _notify();
  }

  Future<int?> _weekDays() async {
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
      final days = {
        for (final g in await ApiService.getWorkouts())
          if (g.completedAt != null && !g.completedAt!.isBefore(start))
            DateTime(g.completedAt!.year, g.completedAt!.month, g.completedAt!.day)
      };
      return days.length;
    } catch (_) {
      return null;
    }
  }

  Future<void> setWeeklyGoal(int days) => ProfileExtras.setWeeklyGoal(days);

  Future<void> setNotifications(bool on) async {
    await ProfileStore.save(profile.copyWith(notifications: on));
    await PushService.setEnabled(on);
  }

  // ------------------------------------------------------------ Sửa hồ sơ + ảnh đại diện
  String? _avatar;
  final _picked = <String>[];

  /// Ảnh đại diện đang chọn (chưa lưu).
  String? get avatar => _avatar;

  void removeAvatar() {
    _avatar = null;
    _notify();
  }

  /// Chọn ảnh, chép vào thư mục app. Trả false nếu lỗi, true nếu thành công hoặc người dùng hủy.
  Future<bool> pickAvatar(AvatarSource source) async {
    try {
      final x = await ImagePicker().pickImage(
        source: source == AvatarSource.camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (x == null) return true;
      final dir = await getApplicationDocumentsDirectory();
      final ext = x.path.contains('.') ? x.path.substring(x.path.lastIndexOf('.')) : '.jpg';
      // Tên theo user id + thời điểm: tên mới mỗi lần để Image.file không dùng ảnh cũ trong cache.
      final dest = '${dir.path}/avatar_${Session.userId ?? 'local'}_${DateTime.now().millisecondsSinceEpoch}$ext';
      await File(x.path).copy(dest);
      _picked.add(dest);
      _avatar = dest;
      _notify();
      return true;
    } catch (e) {
      debugPrint('Chọn ảnh đại diện thất bại: $e');
      return false;
    }
  }

  /// Kiểm tra và lưu hồ sơ. [dob] là "dd/mm/yyyy" hoặc chỉ năm.
  Future<ProfileSaveResult> saveProfile({
    required String name,
    required String? gender,
    required String goal,
    required String dob,
    required String height,
    required String weight,
  }) async {
    final h = double.tryParse(height.trim().replaceAll(',', '.'));
    final w = double.tryParse(weight.trim().replaceAll(',', '.'));
    final y = int.tryParse(dob.split('/').last);
    if (height.isNotEmpty && (h == null || h < 50 || h > 250)) return ProfileSaveResult.errHeight;
    if (weight.isNotEmpty && (w == null || w < 20 || w > 400)) return ProfileSaveResult.errWeight;
    if (dob.isNotEmpty && (y == null || y < 1900 || y > DateTime.now().year)) return ProfileSaveResult.errYear;
    final old = profile.avatarPath;
    final oldW = profile.weightKg;
    await ProfileStore.save(UserProfile(
      name: name.trim(),
      gender: gender ?? '',
      goal: goal,
      birthYear: y,
      heightCm: h,
      weightKg: w,
      notifications: profile.notifications,
      avatarPath: _avatar,
    ));
    if (w != null && w != oldW) await ProfileExtras.logWeight(w, heightCm: h);
    if (old != _avatar) {
      ProfileExtras.syncAvatar(_avatar);
      if (old != null) File(old).delete().ignore();
    }
    return ProfileSaveResult.ok;
  }

  // ------------------------------------------------------------ Cân nặng
  List<WeightEntry> get weights => ProfileExtras.weights.value;

  /// Ghi cân nặng mới; trả false nếu giá trị không hợp lệ.
  Future<bool> addWeight(String text) async {
    final kg = double.tryParse(text.trim().replaceAll(',', '.'));
    if (kg == null || kg < 20 || kg > 400) return false;
    await ProfileExtras.logWeight(kg);
    await ProfileStore.save(profile.copyWith(weightKg: kg)); // cân nặng hiện tại = bản ghi mới nhất
    return true;
  }

  Future<void> deleteWeight(WeightEntry e) => ProfileExtras.deleteWeight(e);

  // ------------------------------------------------------------ Lịch sử / thành tích
  List<WorkoutLog>? _logs;
  Map<String, String> _names = {};
  bool _failed = false;

  List<WorkoutLog>? get logs => _logs;
  Map<String, String> get names => _names;
  bool get failed => _failed;
  int get totalReps => (_logs ?? const <WorkoutLog>[]).fold<int>(0, (a, g) => a + g.totalReps);
  int get streak => currentStreak(_logs ?? const <WorkoutLog>[], DateTime.now());

  Future<void> loadLogs() async {
    _failed = false;
    _notify();
    try {
      _names = await loadExerciseNames();
    } catch (_) {}
    try {
      _logs = newestFirst(await ApiService.getWorkouts());
    } catch (_) {
      _failed = true;
    }
    _notify();
  }

  // ------------------------------------------------------------ Cài đặt
  Future<void> setLanguage(String? code) => setLocaleMode(code == null || code == 'system' ? null : Locale(code));
  Future<void> setTheme(ThemeMode? m) => setThemeMode(m ?? ThemeMode.system);

  Future<void> clearSchedule() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('schedule_items');
  }

  Future<void> clearProfile() => ProfileStore.clear();
}
