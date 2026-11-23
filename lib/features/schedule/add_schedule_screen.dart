import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../core/theme.dart';
import '../../data/api_service.dart';
import '../../data/exercise.dart';
import '../../ui/ui.dart';
import 'schedule_repository.dart';

/// Form thêm lịch tập. [exercise] có sẵn thì bỏ bước chọn bài. Trả true khi đã lưu.
class AddScheduleScreen extends StatefulWidget {
  const AddScheduleScreen({
    super.key,
    this.exercise,
    this.initialDay,
    this.repository,
    this.loadExercises,
  });
  final Exercise? exercise;
  final DateTime? initialDay;
  final ScheduleRepository? repository;
  final Future<List<Exercise>> Function()? loadExercises;

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  late final repo = widget.repository ?? ScheduleRepository();
  late Exercise? exercise = widget.exercise;
  late DateTime day = widget.initialDay ?? DateTime.now();
  TimeOfDay time = const TimeOfDay(hour: 18, minute: 0);
  int sets = 3, reps = 12;

  Future<void> _pickExercise() async {
    final List<Exercise> list;
    try {
      list = await (widget.loadExercises ?? ApiService.getExercises)();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.loadExercisesFailed)));
      }
      return;
    }
    if (!mounted) return;
    final r = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.8,
        child: ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) => ListTile(
            title: Text(cap(list[i].displayName)),
            subtitle: Text(cap(list[i].displayMuscleGroup)),
            onTap: () => Navigator.pop(context, list[i]),
          ),
        ),
      ),
    );
    if (r != null) setState(() => exercise = r);
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d != null) setState(() => day = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: time);
    if (t != null) setState(() => time = t);
  }

  Future<void> _save() async {
    final ex = exercise!;
    await repo.add(ScheduleItem(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      exerciseId: ex.id,
      exerciseName: cap(ex.displayName),
      at: DateTime(day.year, day.month, day.day, time.hour, time.minute),
      sets: sets,
      reps: reps,
    ));
    if (mounted) Navigator.pop(context, true);
  }

  Widget _row(String label, String value, VoidCallback onTap, {Key? key}) => NeonCard(
        key: key,
        onTap: onTap,
        child: Row(children: [
          Text(label, style: TextStyle(color: context.fit.muted)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(value,
                  textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );

  Widget _stepper(String label, int v, ValueChanged<int> on) => NeonCard(
        child: Row(children: [
          Expanded(child: Text(label)),
          IconButton(
              tooltip: context.l10n.decreaseField(label),
              onPressed: v > 1 ? () => on(v - 1) : null,
              icon: const Icon(Icons.remove_circle_outline)),
          Text('$v', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          IconButton(
              tooltip: context.l10n.increaseField(label),
              onPressed: v < 99 ? () => on(v + 1) : null,
              icon: const Icon(Icons.add_circle_outline)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final l = MaterialLocalizations.of(context);
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.addScheduleTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _row(t.fieldExercise, exercise == null ? t.pickExercise : cap(exercise!.displayName), _pickExercise,
              key: const Key('pickExercise')),
          const SizedBox(height: 12),
          _row(t.fieldDate, l.formatFullDate(day), _pickDay),
          const SizedBox(height: 12),
          _row(t.fieldTime, l.formatTimeOfDay(time, alwaysUse24HourFormat: true), _pickTime),
          const SizedBox(height: 12),
          _stepper(t.fieldSets, sets, (v) => setState(() => sets = v)),
          const SizedBox(height: 12),
          _stepper(t.fieldReps, reps, (v) => setState(() => reps = v)),
          const SizedBox(height: 24),
          GradientButton(
            onPressed: exercise == null ? null : _save,
            icon: Icons.check,
            child: Text(t.saveSchedule),
          ),
        ],
      ),
    );
  }
}
