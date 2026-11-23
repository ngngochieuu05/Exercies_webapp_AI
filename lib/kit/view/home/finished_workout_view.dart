import 'package:material_ui/material_ui.dart';

import '../../../core/locale_mode.dart';
import '../../../data/api_service.dart';
import '../../../data/workout_log.dart';
import '../../common/colo_extension.dart';
import '../../common_widget/round_button.dart';

class FinishedWorkoutView extends StatefulWidget {
  /// null -> lấy buổi mới nhất từ backend.
  final WorkoutLog? log;
  final Future<List<WorkoutLog>> Function()? loadLogs;
  final Future<Map<String, String>> Function()? loadNames;
  const FinishedWorkoutView({super.key, this.log, this.loadLogs, this.loadNames});

  @override
  State<FinishedWorkoutView> createState() => _FinishedWorkoutViewState();
}

class _FinishedWorkoutViewState extends State<FinishedWorkoutView> {
  WorkoutLog? _log;
  Map<String, String> _names = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _names = await (widget.loadNames ?? loadExerciseNames)();
    } catch (_) {}
    try {
      _log = widget.log ?? newestFirst(await (widget.loadLogs ?? ApiService.getWorkouts)()).firstOrNull;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Widget _stat(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: TextStyle(color: TColor.gray, fontSize: 13)),
          Flexible(child: Text(value, textAlign: TextAlign.right, style: TextStyle(color: TColor.black, fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
      );

  Widget _summary(BuildContext context) {
    final l = context.l10n;
    if (_loading) return const Center(child: CircularProgressIndicator());
    final g = _log;
    if (g == null) return Center(child: Text(l.actNoWorkout, style: TextStyle(color: TColor.gray)));
    final t = g.completedAt;
    final d = g.durationSec;
    return Column(children: [
      _stat(l.actExercise, _names[g.exerciseId] ?? g.exerciseId),
      _stat(l.actSets, '${g.sets}'),
      _stat(l.actReps, '${g.reps} (${l.actTotalReps(g.totalReps)})'),
      _stat(l.actDuration, l.actDurationValue(d ~/ 60, d % 60)),
      if (t != null) _stat(l.actCompletedAt, MaterialLocalizations.of(context).formatShortDate(t) + ' ' + MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(t), alwaysUse24HourFormat: true)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
        
              const SizedBox(height: 20,),
              Image.asset(
                "assets/kit/img/complete_workout.png",
                height: media.width * 0.5,
                fit: BoxFit.fitHeight,
              ),
        
              const SizedBox(
                height: 20,
              ),
        
              Text(
                context.l10n.kitFinishedTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: TColor.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              Expanded(child: SingleChildScrollView(child: _summary(context))),
               RoundButton(
                  title: context.l10n.kitFinishedBack,
                  onPressed: () {
                    Navigator.pop(context);
                  }),

                 const SizedBox(
                height: 8,
              ),



            ],
          ),
        ),
      ),
    );
  }
}
