import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../core/theme.dart';
import '../../data/api_service.dart';
import '../../data/exercise.dart';
import '../pose/pose_rule.dart';
import '../pose/pose_screen.dart';
import '../schedule/add_schedule_screen.dart';
import '../../ui/ui.dart';
import 'exercise_card.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});
  final Exercise exercise;

  Widget _chip(BuildContext context, IconData icon, String text) {
    final f = context.fit;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: f.cardAlt,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: f.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: f.text, fontSize: 13)),
      ]),
    );
  }

  Widget _heading(BuildContext context, String s) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(s,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
      );

  /// Các bước dạng timeline: số thứ tự trong vòng tròn, nối nhau bằng đường dọc.
  Widget _steps(BuildContext context, List<String> steps) {
    final f = context.fit;
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: cs.primary,
                child: Text('${i + 1}',
                    style: TextStyle(color: cs.onPrimary, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              if (i < steps.length - 1) Expanded(child: Container(width: 2, color: f.border)),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14, top: 3),
                child: Text(steps[i], style: TextStyle(color: f.text, height: 1.4)),
              ),
            ),
          ]),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final ex = exercise;
    final f = context.fit;
    final l = context.l10n;
    final hasVi = appLang == 'vi' && ex.nameVi?.isNotEmpty == true;
    return Scaffold(
      appBar: AppBar(title: Text(cap(ex.displayName))),
      body: FutureBuilder<PoseRule?>(
        future: PoseRule.forExercise(ex.id),
        builder: (context, snap) {
          final rule = snap.data;
          final fallback = ex.displayInstructions ?? '';
          final steps = rule != null && rule.steps.isNotEmpty
              ? rule.steps
              : [
                  for (final s in fallback.split(RegExp(r'(?<=[.!?])\s+')))
                    if (s.trim().isNotEmpty) s.trim(),
                ];
          final secondary = ex.displaySecondaryMuscles;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Center(child: ImagePlaceholder(size: 120, icon: Icons.fitness_center)),
              const SizedBox(height: 16),
              Text(cap(ex.displayName),
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800, color: f.text)),
              if (hasVi) Text(cap(ex.name), style: TextStyle(color: f.muted)),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _chip(context, Icons.accessibility_new, l.muscleGroupLabel(cap(ex.displayMuscleGroup))),
                _chip(context, Icons.fitness_center, l.equipmentLabel(equipmentLabel(context, ex))),
                if (ex.target.isNotEmpty)
                  _chip(context, Icons.adjust, l.targetLabel(cap(ex.displayTarget))),
                if (secondary.isNotEmpty)
                  _chip(context, Icons.add_circle_outline, l.secondaryMusclesLabel(secondary.map(cap).join(', '))),
              ]),
              _heading(context, l.stepByStep),
              if (steps.isEmpty)
                Text(l.noInstructions, style: TextStyle(color: f.muted))
              else
                _steps(context, steps),
              if (rule != null && rule.tips.isNotEmpty) ...[
                _heading(context, l.tips),
                NeonCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final tip in rule.tips)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(Icons.lightbulb_outline,
                              size: 16, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 8),
                          Expanded(child: Text(tip, style: TextStyle(color: f.text))),
                        ]),
                      ),
                  ]),
                ),
              ],
              const SizedBox(height: 24),
              GradientButton(
                icon: Icons.event_available,
                child: Text(l.addToSchedule),
                onPressed: () async {
                  final ok = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(builder: (_) => AddScheduleScreen(exercise: ex)));
                  if (ok == true && context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l.scheduleAdded)));
                  }
                },
              ),
              const SizedBox(height: 12),
              if (snap.connectionState != ConnectionState.done)
                const Center(child: CircularProgressIndicator())
              else if (rule != null)
                GradientButton(
                  icon: Icons.camera_alt,
                  child: Text(l.checkFormWithCamera),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PoseScreen(
                        rule: rule,
                        onSubmit: (id, reps, sets, dur) =>
                            ApiService.postWorkout(id, reps: reps, sets: sets, durationSec: dur),
                      ),
                    ),
                  ),
                )
              else
                Text(l.poseNotSupported, style: TextStyle(color: f.muted)),
            ],
          );
        },
      ),
    );
  }
}
