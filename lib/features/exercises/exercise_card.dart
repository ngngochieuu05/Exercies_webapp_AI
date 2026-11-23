import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../core/theme.dart';
import '../../data/exercise.dart';
import '../../ui/ui.dart';
import 'exercise_detail_screen.dart';

/// Nhãn danh mục: vi dùng category_vi của dữ liệu khi có; còn lại dùng ARB, khóa lạ thì viết hoa chữ đầu.
String categoryLabel(BuildContext c, Exercise e) {
  final l = c.l10n;
  if (appLang == 'vi' && e.categoryVi?.isNotEmpty == true) return cap(e.categoryVi!);
  return switch (e.category.toLowerCase().trim()) {
    'waist' => l.categoryWaist,
    'upper arms' => l.categoryUpperArms,
    'lower arms' => l.categoryLowerArms,
    'upper legs' => l.categoryUpperLegs,
    'lower legs' => l.categoryLowerLegs,
    'back' => l.categoryBack,
    'chest' => l.categoryChest,
    'shoulders' => l.categoryShoulders,
    'cardio' => l.categoryCardio,
    'neck' => l.categoryNeck,
    _ => cap(e.displayCategory),
  };
}

String equipmentLabel(BuildContext c, Exercise e) {
  final l = c.l10n;
  if (appLang == 'vi' && e.equipmentVi?.isNotEmpty == true) return cap(e.equipmentVi!);
  return switch (e.equipment.toLowerCase().trim()) {
    'body weight' => l.equipmentBodyWeight,
    'dumbbell' => l.equipmentDumbbell,
    'barbell' => l.equipmentBarbell,
    'cable' => l.equipmentCable,
    'leverage machine' => l.equipmentLeverageMachine,
    'band' => l.equipmentBand,
    'smith machine' => l.equipmentSmithMachine,
    'kettlebell' => l.equipmentKettlebell,
    'weighted' => l.equipmentWeighted,
    'stability ball' => l.equipmentStabilityBall,
    'ez barbell' => l.equipmentEzBarbell,
    _ => cap(e.displayEquipment),
  };
}

class ExerciseCard extends StatefulWidget {
  final Exercise exercise;
  const ExerciseCard({super.key, required this.exercise});

  @override
  State<ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<ExerciseCard> {
  bool expanded = false;

  Widget _placeholder() => const ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final url = (ex.gifUrl?.isNotEmpty ?? false) ? ex.gifUrl : ex.image;
    final l = context.l10n;
    final instr = ex.displayInstructions;
    return NeonCard(
      onTap: () => setState(() => expanded = !expanded),
      padding: EdgeInsets.zero,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: url == null || url.isEmpty
                        ? _placeholder()
                        : Image.network(
                            url,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _placeholder(),
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cap(ex.displayName),
                          style: t.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.muscleGroupLabel(cap(ex.displayMuscleGroup)),
                          style: t.textTheme.bodySmall?.copyWith(
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  Chip(
                    label: Text(categoryLabel(context, ex)),
                    backgroundColor: cs.surfaceContainerHighest,
                    side: BorderSide(color: context.fit.border),
                  ),
                  Chip(
                    label: Text(equipmentLabel(context, ex)),
                    backgroundColor: cs.surfaceContainerHighest,
                    side: BorderSide(color: context.fit.border),
                  ),
                  Chip(
                    label: Text(
                      l.targetLabel(cap(ex.displayTarget)),
                      style: TextStyle(color: cs.secondary),
                    ),
                    backgroundColor: cs.surfaceContainerHighest,
                    side: BorderSide(color: context.fit.border),
                  ),
                ],
              ),
              if (expanded) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  l.howToTitle,
                  style: t.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  (instr == null || instr.isEmpty)
                      ? l.noInstructions
                      : instr,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExerciseDetailScreen(exercise: ex),
                      ),
                    ),
                    child: Text(l.viewDetails),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
