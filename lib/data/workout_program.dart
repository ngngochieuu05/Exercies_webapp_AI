import 'exercise.dart';

enum ProgramKind { fullbody, upper, lower, abs }

/// "Chương trình" tính từ dữ liệu bài tập (không có bảng riêng).
class WorkoutProgram {
  WorkoutProgram(this.kind, this.exercises, {this.sets = 2, this.reps = 12});

  final ProgramKind kind;
  final List<Exercise> exercises;
  final int sets, reps;

  /// Ước tính: mỗi hiệp = reps * 3 giây + 30 giây nghỉ. Không đo thật.
  int get minutes => (exercises.length * sets * (reps * 3 + 30) / 60).round();

  /// Equipment duy nhất, giữ thứ tự xuất hiện.
  List<Exercise> get equipmentSamples {
    final seen = <String>{};
    return [for (final e in exercises) if (seen.add(e.equipment)) e];
  }

  static const _groups = <ProgramKind, List<List<String>>>{
    ProgramKind.upper: [['chest'], ['back'], ['shoulders'], ['upper arms'], ['lower arms']],
    ProgramKind.lower: [['upper legs'], ['lower legs']],
    ProgramKind.abs: [['waist']],
    ProgramKind.fullbody: [['chest', 'back', 'shoulders'], ['upper legs', 'lower legs'], ['waist'], ['cardio']],
  };
  static const _size = {ProgramKind.fullbody: 12, ProgramKind.upper: 10, ProgramKind.lower: 10, ProgramKind.abs: 12};

  /// Mỗi nhóm cơ xếp bài có luật pose trước, rồi 'body weight', rồi thứ tự gốc; lấy xen kẽ giữa các nhóm.
  static List<WorkoutProgram> build(List<Exercise> all, Set<String> poseIds) {
    int rank(Exercise e) => (poseIds.contains(e.id) ? 0 : 2) + (e.equipment == 'body weight' ? 0 : 1);
    final out = <WorkoutProgram>[];
    for (final kind in ProgramKind.values) {
      final lists = [
        for (final g in _groups[kind]!)
          ([for (final e in all) if (g.contains(e.bodyPart)) e]..sort((a, b) => rank(a).compareTo(rank(b)))),
      ];
      final picked = <Exercise>[];
      for (var i = 0; picked.length < _size[kind]! && lists.any((l) => i < l.length); i++) {
        for (final l in lists) {
          if (i < l.length && picked.length < _size[kind]!) picked.add(l[i]);
        }
      }
      if (picked.isNotEmpty) out.add(WorkoutProgram(kind, picked));
    }
    return out;
  }
}
