import '../core/locale_mode.dart';

class Exercise {
  final String id, name, category, bodyPart, equipment, muscleGroup, target;
  final Map<String, String> instructions;
  final List<String> secondaryMuscles;
  final String? image, gifUrl;
  final String? nameVi, categoryVi, bodyPartVi, equipmentVi, targetVi, muscleGroupVi;
  final List<String> secondaryMusclesVi;

  /// Nhãn hiển thị theo ngôn ngữ hiện tại: vi -> bản _vi (rơi về en), en -> bản en.
  String get displayName => _or(nameVi, name);
  String get displayMuscleGroup => _or(muscleGroupVi, muscleGroup);
  String get displayTarget => _or(targetVi, target);
  String get displayEquipment => _or(equipmentVi, equipment);
  String get displayCategory => _or(categoryVi, category);
  static String _or(String? vi, String en) => (appLang == 'vi' && vi != null && vi.isNotEmpty) ? vi : en;
  List<String> get displaySecondaryMuscles =>
      appLang == 'vi' && secondaryMusclesVi.isNotEmpty ? secondaryMusclesVi : secondaryMuscles;

  /// Hướng dẫn dạng đoạn văn theo ngôn ngữ hiện tại.
  String? get displayInstructions => appLang == 'vi' ? instructions['vi'] ?? instructions['en'] : instructions['en'];

  Exercise.fromJson(Map<String, dynamic> j)
      : id = '${j['id'] ?? ''}',
        name = j['name'] ?? '',
        category = j['category'] ?? '',
        bodyPart = j['body_part'] ?? '',
        equipment = j['equipment'] ?? '',
        muscleGroup = j['muscle_group'] ?? '',
        target = j['target'] ?? '',
        instructions = {
          for (final e in ((j['instructions'] as Map?) ?? {}).entries) '${e.key}': '${e.value}'
        },
        secondaryMuscles = [for (final s in (j['secondary_muscles'] as List?) ?? []) '$s'],
        image = j['image'],
        gifUrl = j['gif_url'],
        nameVi = j['name_vi'],
        categoryVi = j['category_vi'],
        bodyPartVi = j['body_part_vi'],
        equipmentVi = j['equipment_vi'],
        targetVi = j['target_vi'],
        muscleGroupVi = j['muscle_group_vi'],
        secondaryMusclesVi = [for (final s in (j['secondary_muscles_vi'] as List?) ?? []) '$s'];
}
