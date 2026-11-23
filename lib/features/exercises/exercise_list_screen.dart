import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../data/api_service.dart';
import '../../ui/ui.dart';
import '../../data/exercise.dart';
import 'exercise_card.dart';

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  List<Exercise> exercises = [];
  bool loading = false;
  String? error;
  String query = '';
  String? category;

  @override
  void initState() {
    super.initState();
    fetch();
  }

  Future<void> fetch() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final r = await ApiService.getExercises();
      if (mounted) setState(() => exercises = r);
    } catch (e) {
      if (mounted) setState(() => error = context.l10n.loadError('$e'));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  bool _has(String a) => a.toLowerCase().contains(query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filters = [
      ('Cardio', l.filterCardio),
      ('Chest', l.filterChest),
      ('Back', l.filterBack),
      ('Waist', l.filterWaist),
      ('Upper Arms', l.filterUpperArms),
      ('Upper Legs', l.filterUpperLegs),
    ];
    final shown = exercises
        .where(
          (e) =>
              (_has(e.name) ||
                  _has(e.nameVi ?? '') ||
                  _has(e.targetVi ?? '') ||
                  _has(e.muscleGroupVi ?? '') ||
                  _has(e.target) ||
                  _has(e.equipment) ||
                  _has(e.muscleGroup)) &&
              (category == null ||
                  e.category.toLowerCase() == category!.toLowerCase()),
        )
        .toList();
    Widget body;
    if (loading) {
      body = const SkeletonList();
    } else if (error != null) {
      body = StateMessage(
        text: error!,
        icon: Icons.cloud_off,
        isError: true,
        onRetry: fetch,
      );
    } else if (shown.isEmpty) {
      body = StateMessage(text: l.noExercisesFound);
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: shown.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => ExerciseCard(exercise: shown[i]),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ScreenHeader(l.exercisesTitle, subtitle: l.exercisesSubtitle),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setState(() => query = v),
                    decoration: InputDecoration(
                      hintText: l.searchHint,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final (key, label) in [
                          (null, l.filterAll),
                          ...filters,
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: NeonChip(
                              selected: category == key,
                              onTap: () => setState(() => category = key),
                              label: label,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
