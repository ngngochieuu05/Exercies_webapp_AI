import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide Session;

import 'session.dart';

const progressAngles = ['front', 'back', 'left', 'right'];

/// Một ảnh tiến trình kèm số đo tại thời điểm chụp.
class ProgressPhoto {
  final String id, angle;
  final DateTime takenAt;
  final String? localPath; // file trong thư mục documents của máy
  final bool synced; // đã tải lên Supabase Storage
  final double? weightKg, heightCm, bodyFatPct;

  const ProgressPhoto({
    required this.id,
    required this.takenAt,
    this.angle = 'front',
    this.localPath,
    this.synced = false,
    this.weightKg,
    this.heightCm,
    this.bodyFatPct,
  });

  double? get bmi => (weightKg == null || heightCm == null || heightCm! <= 0)
      ? null
      : weightKg! / ((heightCm! / 100) * (heightCm! / 100));

  ProgressPhoto copyWith({String? localPath, bool? synced}) => ProgressPhoto(
        id: id,
        takenAt: takenAt,
        angle: angle,
        localPath: localPath ?? this.localPath,
        synced: synced ?? this.synced,
        weightKg: weightKg,
        heightCm: heightCm,
        bodyFatPct: bodyFatPct,
      );

  Map<String, dynamic> toLocalJson() => {
        'id': id,
        'taken_at': takenAt.toUtc().toIso8601String(),
        'angle': angle,
        'local_path': localPath,
        'synced': synced,
        'weight_kg': weightKg,
        'height_cm': heightCm,
        'body_fat_pct': bodyFatPct,
      };

  factory ProgressPhoto.fromJson(Map<String, dynamic> j) => ProgressPhoto(
        id: '${j['id']}',
        takenAt: DateTime.parse('${j['taken_at']}').toLocal(),
        angle: progressAngles.contains(j['angle']) ? '${j['angle']}' : 'front',
        localPath: j['local_path'] as String?,
        synced: j['synced'] as bool? ?? true,
        weightKg: (j['weight_kg'] as num?)?.toDouble(),
        heightCm: (j['height_cm'] as num?)?.toDouble(),
        bodyFatPct: (j['body_fat_pct'] as num?)?.toDouble(),
      );
}

/// Kho ảnh tiến trình. Nguồn chính là máy (file + shared_preferences theo user id);
/// tài khoản Supabase thì đồng bộ thêm lên bucket `progress-photos` + bảng `progress_photos`
/// (migration 0007). Khách chỉ lưu trên máy.
class ProgressPhotoStore {
  static const bucket = 'progress-photos';
  static final photos = ValueNotifier<List<ProgressPhoto>>(const []);
  static String? _uid;

  static String _key(String uid) => 'progress_photos:$uid';
  static bool get _cloud => Session.configured && !Session.isGuest && Session.userId != null;
  static SupabaseClient get _db => Supabase.instance.client;

  static String newId() {
    final r = Random.secure();
    String h(int n) => List.generate(n, (_) => r.nextInt(16).toRadixString(16)).join();
    const variant = '89ab';
    return '${h(8)}-${h(4)}-4${h(3)}-${variant[r.nextInt(4)]}${h(3)}-${h(12)}';
  }

  static Future<List<ProgressPhoto>> _readLocal(String uid) async {
    try {
      final s = (await SharedPreferences.getInstance()).getString(_key(uid));
      if (s == null) return [];
      return (jsonDecode(s) as List).map((e) => ProgressPhoto.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _writeLocal(String uid, List<ProgressPhoto> l) async {
    l.sort((a, b) => b.takenAt.compareTo(a.takenAt));
    if (_uid == uid) photos.value = List.unmodifiable(l);
    try {
      await (await SharedPreferences.getInstance()).setString(_key(uid), jsonEncode(l.map((e) => e.toLocalJson()).toList()));
    } catch (_) {}
  }

  /// Tải danh sách (cục bộ trước, rồi hợp nhất với server nếu đăng nhập) và thử tải lên lại ảnh chưa đồng bộ.
  static Future<void> load() async {
    final uid = Session.userId;
    _uid = uid;
    if (uid == null) {
      photos.value = const [];
      return;
    }
    var list = await _readLocal(uid);
    list.sort((a, b) => b.takenAt.compareTo(a.takenAt));
    photos.value = List.unmodifiable(list);
    if (!_cloud) return;
    try {
      final rows = await _db.from('progress_photos').select().eq('user_id', uid);
      final remote = (rows as List).cast<Map<String, dynamic>>();
      final remoteIds = {for (final r in remote) '${r['id']}'};
      // Ảnh đã đồng bộ nhưng bị xóa trên server (máy khác) -> bỏ khỏi máy này.
      list = list.where((p) => !p.synced || remoteIds.contains(p.id)).toList();
      final have = {for (final p in list) p.id};
      for (final r in remote) {
        if (have.contains('${r['id']}')) continue;
        final p = ProgressPhoto.fromJson({...r, 'synced': true, 'local_path': null});
        final path = await _download(uid, p.id, '${r['storage_path']}');
        list.add(p.copyWith(localPath: path, synced: true));
      }
      await _writeLocal(uid, list);
      for (final p in List.of(list)) {
        if (!p.synced) await _upload(uid, p);
      }
    } catch (e) {
      debugPrint('Đồng bộ ảnh tiến trình thất bại (dùng bản trên máy): $e');
    }
  }

  static Future<String?> _download(String uid, String id, String storagePath) async {
    try {
      final bytes = await _db.storage.from(bucket).download(storagePath);
      return await _writeFile(id, bytes);
    } catch (e) {
      debugPrint('Không tải được ảnh $id: $e');
      return null;
    }
  }

  static Future<String> _writeFile(String id, List<int> bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final d = Directory('${dir.path}/progress_photos');
    if (!d.existsSync()) d.createSync(recursive: true);
    final f = File('${d.path}/$id.jpg');
    await f.writeAsBytes(bytes, flush: true);
    return f.path;
  }

  static String _remotePath(String uid, String id) => '$uid/$id.jpg';

  static Future<bool> _upload(String uid, ProgressPhoto p) async {
    final path = p.localPath;
    if (path == null || !File(path).existsSync()) return false;
    try {
      await _db.storage.from(bucket).upload(
            _remotePath(uid, p.id),
            File(path),
            fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
          );
      await _db.from('progress_photos').upsert({
        'id': p.id,
        'user_id': uid,
        'taken_at': p.takenAt.toUtc().toIso8601String(),
        'angle': p.angle,
        'storage_path': _remotePath(uid, p.id),
        'weight_kg': p.weightKg,
        'height_cm': p.heightCm,
        'bmi': p.bmi,
        'body_fat_pct': p.bodyFatPct,
      });
      final list = [for (final x in photos.value) x.id == p.id ? x.copyWith(synced: true) : x];
      await _writeLocal(uid, list);
      return true;
    } catch (e) {
      debugPrint('Tải ảnh tiến trình lên thất bại: $e');
      return false;
    }
  }

  /// Lưu ảnh chụp ([sourcePath] là file tạm của camera) cùng số đo. Trả về true nếu đã đồng bộ lên đám mây
  /// (hoặc không cần đồng bộ, như chế độ khách); false nếu chỉ lưu trên máy và sẽ thử lại sau.
  static Future<bool> add({
    required String sourcePath,
    required String angle,
    DateTime? takenAt,
    double? weightKg,
    double? heightCm,
    double? bodyFatPct,
  }) async {
    final uid = Session.userId;
    if (uid == null) throw StateError('Sign in required');
    _uid = uid;
    final id = newId();
    final local = await _writeFile(id, await File(sourcePath).readAsBytes());
    final p = ProgressPhoto(
      id: id,
      takenAt: takenAt ?? DateTime.now(),
      angle: angle,
      localPath: local,
      synced: !_cloud,
      weightKg: weightKg,
      heightCm: heightCm,
      bodyFatPct: bodyFatPct,
    );
    await _writeLocal(uid, [...photos.value, p]);
    File(sourcePath).delete().ignore();
    return _cloud ? await _upload(uid, p) : true;
  }

  static Future<void> delete(String id) async {
    final uid = Session.userId;
    if (uid == null) return;
    final target = photos.value.where((p) => p.id == id).firstOrNull;
    if (target == null) return;
    if (_cloud && target.synced) {
      // Xóa trên server trước: lỗi mạng thì giữ ảnh để khỏi "sống lại" ở lần đồng bộ sau.
      await _db.from('progress_photos').delete().eq('id', id);
      try {
        await _db.storage.from(bucket).remove([_remotePath(uid, id)]);
      } catch (e) {
        debugPrint('Xóa file ảnh trên storage thất bại: $e');
      }
    }
    if (target.localPath != null) File(target.localPath!).delete().ignore();
    await _writeLocal(uid, photos.value.where((p) => p.id != id).toList());
  }
}
