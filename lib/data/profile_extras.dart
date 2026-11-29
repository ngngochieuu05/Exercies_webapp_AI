import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide Session;

import 'session.dart';
import 'user_profile.dart';

class WeightEntry {
  final DateTime day; // chỉ phần ngày
  final double kg;
  const WeightEntry(this.day, this.kg);

  String get key =>
      '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
  Map<String, dynamic> toJson() => {'d': key, 'kg': kg};

  static WeightEntry? tryParse(Map<String, dynamic> j) {
    final d = DateTime.tryParse('${j['d'] ?? j['recorded_on']}');
    final kg = (j['kg'] ?? j['weight_kg']) as num?;
    return d == null || kg == null ? null : WeightEntry(DateTime(d.year, d.month, d.day), kg.toDouble());
  }
}

/// Lịch sử cân nặng, mục tiêu số buổi/tuần và đồng bộ ảnh đại diện.
/// Khách: chỉ lưu trên máy (shared_preferences). Tài khoản Supabase: lưu máy + đồng bộ bảng
/// body_metrics / user_settings và bucket avatars (xem migration 0008); lỗi mạng thì giữ bản máy.
class ProfileExtras {
  static const defaultWeeklyGoal = 3;
  static final weeklyGoal = ValueNotifier<int>(defaultWeeklyGoal);
  static final weights = ValueNotifier<List<WeightEntry>>(const []); // cũ nhất trước
  static String? _uid;

  static SupabaseClient? get _remote {
    if (!Session.configured || Session.isGuest || Session.userId == null) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  /// Đọc bản trên máy rồi (nếu đăng nhập) làm mới từ server.
  static Future<void> load() async {
    final uid = Session.userId;
    _uid = uid;
    weeklyGoal.value = defaultWeeklyGoal;
    weights.value = const [];
    if (uid == null) return;
    final p = await _prefs();
    if (p != null) {
      weeklyGoal.value = p.getInt('weekly_goal:$uid') ?? defaultWeeklyGoal;
      try {
        final raw = p.getString('weights:$uid');
        if (raw != null) weights.value = _parse(jsonDecode(raw) as List);
      } catch (_) {}
    }
    await _pull(uid);
  }

  static List<WeightEntry> _parse(List l) => [
        for (final e in l) WeightEntry.tryParse(Map<String, dynamic>.from(e as Map)),
      ].whereType<WeightEntry>().toList()
        ..sort((a, b) => a.day.compareTo(b.day));

  static Future<void> _pull(String uid) async {
    final c = _remote;
    if (c == null) return;
    try {
      final rows = await c.from('body_metrics').select('recorded_on, weight_kg').order('recorded_on');
      final s = await c.from('user_settings').select().maybeSingle();
      if (_uid != uid) return;
      if (rows.isNotEmpty) {
        weights.value = _parse(rows);
        await _saveWeights();
      }
      if (s != null) {
        weeklyGoal.value = (s['weekly_goal_days'] as num?)?.toInt() ?? weeklyGoal.value;
        await (await _prefs())?.setInt('weekly_goal:$uid', weeklyGoal.value);
        await _pullAvatar(c, s['avatar_path'] as String?);
      }
    } catch (e) {
      debugPrint('Không tải được dữ liệu hồ sơ mở rộng: $e');
    }
  }

  static Future<void> _saveWeights() async {
    final uid = _uid;
    if (uid == null) return;
    await (await _prefs())?.setString('weights:$uid', jsonEncode([for (final w in weights.value) w.toJson()]));
  }

  /// Ghi cân nặng cho [day] (mặc định hôm nay); ghi đè nếu đã có bản ghi cùng ngày.
  static Future<void> logWeight(double kg, {DateTime? day, double? heightCm}) async {
    if (_uid == null) return;
    final n = day ?? DateTime.now();
    final e = WeightEntry(DateTime(n.year, n.month, n.day), kg);
    weights.value = [...weights.value.where((w) => w.key != e.key), e]..sort((a, b) => a.day.compareTo(b.day));
    await _saveWeights();
    final c = _remote;
    if (c == null) return;
    try {
      await c.from('body_metrics').upsert({
        'recorded_on': e.key,
        'weight_kg': kg,
        'height_cm': ?heightCm,
      });
    } catch (err) {
      debugPrint('Đồng bộ cân nặng thất bại (giữ bản máy): $err');
    }
  }

  static Future<void> deleteWeight(WeightEntry e) async {
    weights.value = [
      for (final w in weights.value)
        if (w.key != e.key) w
    ];
    await _saveWeights();
    final c = _remote;
    if (c == null) return;
    try {
      await c.from('body_metrics').delete().eq('recorded_on', e.key);
    } catch (_) {}
  }

  static Future<void> setWeeklyGoal(int days) async {
    final uid = _uid;
    if (uid == null) return;
    weeklyGoal.value = days.clamp(1, 7);
    await (await _prefs())?.setInt('weekly_goal:$uid', weeklyGoal.value);
    await _upsertSettings({'weekly_goal_days': weeklyGoal.value});
  }

  static Future<void> _upsertSettings(Map<String, dynamic> patch) async {
    final c = _remote;
    if (c == null) return;
    try {
      await c.from('user_settings').upsert({...patch, 'updated_at': DateTime.now().toUtc().toIso8601String()});
    } catch (e) {
      debugPrint('Đồng bộ cài đặt thất bại (giữ bản máy): $e');
    }
  }

  // ---- Ảnh đại diện
  static const _bucket = 'avatars';

  /// Đẩy ảnh đại diện (file cục bộ) lên storage; [localPath] null = xóa ảnh trên server.
  static Future<void> syncAvatar(String? localPath) async {
    final c = _remote;
    final uid = Session.userId;
    if (c == null || uid == null) return;
    try {
      final path = '$uid/avatar.jpg';
      if (localPath == null) {
        await c.storage.from(_bucket).remove([path]);
        await _upsertSettings({'avatar_path': null});
      } else {
        await c.storage
            .from(_bucket)
            .upload(path, File(localPath), fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'));
        await _upsertSettings({'avatar_path': path});
      }
    } catch (e) {
      debugPrint('Đồng bộ ảnh đại diện thất bại (giữ bản máy): $e');
    }
  }

  /// Máy mới / mất file: tải ảnh từ server về nếu cục bộ chưa có.
  static Future<void> _pullAvatar(SupabaseClient c, String? remotePath) async {
    if (remotePath == null) return;
    final cur = ProfileStore.profile.value.avatarPath;
    if (cur != null && File(cur).existsSync()) return;
    try {
      final bytes = await c.storage.from(_bucket).download(remotePath);
      final dir = await getApplicationDocumentsDirectory();
      final dest = '${dir.path}/avatar_${Session.userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(dest).writeAsBytes(bytes);
      await ProfileStore.save(ProfileStore.profile.value.copyWith(avatarPath: dest));
    } catch (e) {
      debugPrint('Không tải được ảnh đại diện: $e');
    }
  }

  @visibleForTesting
  static void resetForTest(String? uid) {
    _uid = uid;
    weeklyGoal.value = defaultWeeklyGoal;
    weights.value = const [];
  }
}
