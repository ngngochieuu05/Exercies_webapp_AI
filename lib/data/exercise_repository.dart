import 'api_service.dart';
import '../features/pose/pose_rule.dart';
import 'exercise.dart';
import 'workout_program.dart';

/// Nạp danh sách bài một lần và cache (API -> fallback asset đã nằm trong ApiService).
class ExerciseRepository {
  ExerciseRepository({Future<List<Exercise>> Function()? loader, Future<Set<String>> Function()? poseIds})
      : _loader = loader ?? _loadAll,
        _poseIds = poseIds ?? (() async => {for (final r in await PoseRule.load()) r.exerciseId});

  /// Danh mục bài tập là nội dung tĩnh: đọc từ file kèm app (1 lần, có đủ tên/nhãn tiếng Việt `*_vi`).
  /// API /exercises mới chưa trả các trường `*_vi` (Supabase chưa có cột) và phải gọi 14 trang nên bị bỏ ở đây.
  static Future<List<Exercise>> _loadAll() => ApiService.loadBundledExercises();

  /// Cho phép test thay bằng dữ liệu giả.
  static ExerciseRepository instance = ExerciseRepository();

  final Future<List<Exercise>> Function() _loader;
  final Future<Set<String>> Function() _poseIds;
  Future<List<Exercise>>? _all;
  Future<List<WorkoutProgram>>? _programs;

  /// Lỗi thì bỏ cache để lần sau thử lại.
  Future<List<Exercise>> all() => _all ??= _loader().catchError((Object e) {
        _all = null;
        throw e;
      });

  Future<Exercise?> byId(String id) async {
    for (final e in await all()) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Lọc theo body_part/equipment (giá trị gốc tiếng Anh) và từ khóa (tên/mục tiêu/dụng cụ, vi hoặc en).
  /// shortcut: so khớp chuỗi thường, chưa bỏ dấu tiếng Việt; thêm khi làm màn tìm kiếm.
  Future<List<Exercise>> search({String? bodyPart, String? equipment, String query = ''}) async {
    final q = query.trim().toLowerCase();
    return [
      for (final e in await all())
        if ((bodyPart == null || e.bodyPart == bodyPart) &&
            (equipment == null || e.equipment == equipment) &&
            (q.isEmpty ||
                [e.name, e.nameVi, e.target, e.targetVi, e.equipment, e.equipmentVi]
                    .any((s) => s != null && s.toLowerCase().contains(q))))
          e,
    ];
  }

  Future<List<WorkoutProgram>> programs() =>
      _programs ??= Future(() async => WorkoutProgram.build(await all(), await _poseIds())).catchError((Object e) {
        _programs = null;
        throw e;
      });
}
