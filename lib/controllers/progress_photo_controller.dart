import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/progress_photo_store.dart';
import '../models/session.dart';
import '../models/user_profile.dart';

/// Chênh lệch một chỉ số giữa hai ảnh (null nếu thiếu dữ liệu một trong hai).
class PhotoMetricDiff {
  final double? before, after;
  const PhotoMetricDiff(this.before, this.after);
  double? get diff => (before == null || after == null) ? null : after! - before!;
}

/// Giá trị gợi ý cho form số đo khi chụp.
class CaptureDefaults {
  final double? weightKg, heightCm, bodyFatPct;
  const CaptureDefaults(this.weightKg, this.heightCm, this.bodyFatPct);
}

/// Điều khiển các trang ảnh tiến trình: tải/nhóm theo ngày, chụp + lưu, xóa, chọn so sánh.
class ProgressPhotoController extends ChangeNotifier {
  ProgressPhotoController() {
    ProgressPhotoStore.photos.addListener(_onStore);
  }

  bool _loading = false;
  bool _disposed = false;
  ProgressPhoto? _a, _b;

  bool get loading => _loading;
  bool get isGuest => Session.isGuest;
  List<ProgressPhoto> get photos => ProgressPhotoStore.photos.value;
  ProgressPhoto? get first => _a;
  ProgressPhoto? get second => _b;

  void _onStore() => _notify();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Ngày nhắc chụp tiếp theo (30 ngày sau ảnh mới nhất), null nếu chưa có ảnh.
  DateTime? get nextReminder => photos.isEmpty ? null : photos.first.takenAt.add(const Duration(days: 30));

  Future<void> load() async {
    _loading = true;
    try {
      await ProgressPhotoStore.load();
    } finally {
      _loading = false;
      _notify();
    }
  }

  /// Nhóm theo ngày chụp, mới nhất trước.
  List<MapEntry<DateTime, List<ProgressPhoto>>> get groups => groupByDay(photos);

  static List<MapEntry<DateTime, List<ProgressPhoto>>> groupByDay(List<ProgressPhoto> all) {
    final m = <DateTime, List<ProgressPhoto>>{};
    for (final p in all) {
      m.putIfAbsent(DateTime(p.takenAt.year, p.takenAt.month, p.takenAt.day), () => []).add(p);
    }
    return m.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
  }

  /// Mở máy ảnh; trả về đường dẫn file tạm hoặc null nếu người dùng hủy. Ném lỗi nếu không mở được.
  Future<String?> pickFromCamera() async {
    final shot = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, maxHeight: 1600, imageQuality: 85);
    return shot?.path;
  }

  CaptureDefaults get captureDefaults {
    final p = ProfileStore.profile.value;
    final last = photos.where((e) => e.bodyFatPct != null).firstOrNull;
    return CaptureDefaults(p.weightKg, p.heightCm, last?.bodyFatPct);
  }

  /// Lưu ảnh cùng số đo. True nếu đã đồng bộ (hoặc chế độ khách), false nếu mới lưu trên máy.
  Future<bool> save({
    required String sourcePath,
    required String angle,
    required DateTime takenAt,
    double? weightKg,
    double? heightCm,
    double? bodyFatPct,
  }) =>
      ProgressPhotoStore.add(
        sourcePath: sourcePath,
        angle: angle,
        takenAt: takenAt,
        weightKg: weightKg,
        heightCm: heightCm,
        bodyFatPct: bodyFatPct,
      );

  Future<void> delete(String id) => ProgressPhotoStore.delete(id);

  // --- So sánh ---

  /// Ảnh có thể chọn cho ô còn lại (loại ảnh đã chọn ở ô kia).
  List<ProgressPhoto> selectable(ProgressPhoto? exclude) => photos.where((p) => p.id != exclude?.id).toList();

  void selectFirst(ProgressPhoto p) {
    _a = p;
    _notify();
  }

  void selectSecond(ProgressPhoto p) {
    _b = p;
    _notify();
  }

  bool get canCompare => _a != null && _b != null;

  /// (ảnh cũ, ảnh mới) theo thời gian chụp; null nếu chưa chọn đủ hai ảnh.
  (ProgressPhoto, ProgressPhoto)? get orderedPair {
    final a = _a, b = _b;
    if (a == null || b == null) return null;
    final older = a.takenAt.isBefore(b.takenAt) ? a : b;
    final newer = identical(older, a) ? b : a;
    return (older, newer);
  }

  static PhotoMetricDiff weightDiff(ProgressPhoto a, ProgressPhoto b) => PhotoMetricDiff(a.weightKg, b.weightKg);
  static PhotoMetricDiff bmiDiff(ProgressPhoto a, ProgressPhoto b) => PhotoMetricDiff(a.bmi, b.bmi);
  static PhotoMetricDiff bodyFatDiff(ProgressPhoto a, ProgressPhoto b) => PhotoMetricDiff(a.bodyFatPct, b.bodyFatPct);
  static PhotoMetricDiff heightDiff(ProgressPhoto a, ProgressPhoto b) => PhotoMetricDiff(a.heightCm, b.heightCm);

  @override
  void dispose() {
    _disposed = true;
    ProgressPhotoStore.photos.removeListener(_onStore);
    super.dispose();
  }
}
