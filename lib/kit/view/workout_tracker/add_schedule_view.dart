import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/locale_mode.dart';
import '../../../data/exercise.dart';
import '../../../data/exercise_repository.dart';
import '../../../features/schedule/schedule_repository.dart';
import '../../common/colo_extension.dart';
import '../../common/common.dart';
import '../../common_widget/icon_title_next_row.dart';
import '../../common_widget/round_button.dart';
import 'workout_schedule_view.dart' show syncWorkoutReminder;

class AddScheduleView extends StatefulWidget {
  final DateTime date;

  /// Tải danh sách bài tập; mặc định ApiService.getExercises (test có thể thay).
  final Future<List<Exercise>> Function()? exercisesLoader;

  /// Có giá trị: sửa lịch này thay vì thêm mới.
  final ScheduleItem? item;
  const AddScheduleView({super.key, required this.date, this.exercisesLoader, this.item});

  @override
  State<AddScheduleView> createState() => _AddScheduleViewState();
}

class _AddScheduleViewState extends State<AddScheduleView> {
  Exercise? _exercise;
  late String _difficulty = widget.item?.difficulty ?? 'easy';
  late int _sets = widget.item?.sets ?? 3, _reps = widget.item?.reps ?? 12;
  late DateTime _time = widget.item?.at ?? DateTime.now();
  late bool _remind = widget.item?.remind ?? true;
  List<Exercise>? _all;

  String _diffLabel(String d) {
    final l = context.l10n;
    return switch (d) {
      'medium' => l.schedDiffMedium,
      'hard' => l.schedDiffHard,
      _ => l.schedDiffEasy,
    };
  }

  Future<T?> _sheet<T>(Widget Function(BuildContext) b) =>
      showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        backgroundColor: TColor.white,
        builder: b,
      );

  Future<void> _chooseExercise() async {
    try {
      _all ??= await (widget.exercisesLoader ?? ExerciseRepository.instance.all)();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.schedLoadFailed)));
      return;
    }
    if (!mounted) return;
    final all = _all!;
    final picked = await _sheet<Exercise>((ctx) {
      var q = '';
      return StatefulBuilder(
        builder: (ctx, setS) {
          final k = q.toLowerCase();
          // shortcut: hiện tối đa 50 kết quả khớp, gõ thêm để thu hẹp
          final list = all
              .where(
                (e) =>
                    k.isEmpty ||
                    e.name.toLowerCase().contains(k) ||
                    e.displayName.toLowerCase().contains(k),
              )
              .take(50)
              .toList();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.7,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: ctx.l10n.schedSearchHint,
                      ),
                      onChanged: (v) => setS(() => q = v),
                    ),
                  ),
                  Expanded(
                    child: list.isEmpty
                        ? Center(child: Text(ctx.l10n.schedNoResults))
                        : ListView.builder(
                            itemCount: list.length,
                            itemBuilder: (_, i) => ListTile(
                              title: Text(list[i].displayName),
                              onTap: () => Navigator.pop(ctx, list[i]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
    if (picked != null) setState(() => _exercise = picked);
  }

  Future<T?> _chooseOne<T>(List<T> items, String Function(T) label) =>
      _sheet<T>(
        (ctx) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.5,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final v in items)
                  ListTile(
                    title: Text(label(v)),
                    onTap: () => Navigator.pop(ctx, v),
                  ),
              ],
            ),
          ),
        ),
      );

  Future<void> _save() async {
    final e = _exercise, old = widget.item;
    if (e == null && old == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.schedPickFirst)));
      return;
    }
    final d = widget.date;
    final item = ScheduleItem(
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      exerciseId: e?.id ?? old!.exerciseId,
      exerciseName: e?.displayName ?? old!.exerciseName,
      at: DateTime(d.year, d.month, d.day, _time.hour, _time.minute),
      sets: _sets,
      reps: _reps,
      difficulty: _difficulty,
      done: old?.done ?? false,
      remind: _remind,
    );
    old == null ? await ScheduleRepository().add(item) : await ScheduleRepository().update(item);
    if (!mounted) return;
    await syncWorkoutReminder(context, item);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.schedSaved)));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: TColor.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              "assets/kit/img/closed_btn.png",
              width: 15,
              height: 15,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          widget.item == null ? context.l10n.kitWorkAddSchedule : context.l10n.kitActEditSchedule,
          style: TextStyle(
            color: TColor.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      backgroundColor: TColor.white,
      body: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset("assets/kit/img/date.png", width: 20, height: 20),
                const SizedBox(width: 8),
                Text(
                  dateToString(widget.date, formatStr: "E, dd MMMM yyyy"),
                  style: TextStyle(color: TColor.gray, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              context.l10n.kitWorkTime,
              style: TextStyle(
                color: TColor.black,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(
              height: media.width * 0.35,
              // Không có CupertinoTheme ngầm trong app Material mới nên chữ bánh xe bị trong suốt: đặt style rõ ràng.
              // MaterialApp (material_ui) không kèm CupertinoLocalizations nên bổ sung tại chỗ.
              child: Localizations.override(
                context: context,
                delegates: [GlobalCupertinoLocalizations.delegate],
                child: CupertinoTheme(
                  data: CupertinoThemeData(
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: TextStyle(
                        color: TColor.black,
                        fontSize: 20,
                        fontFamily: "Poppins",
                      ),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    onDateTimeChanged: (newDate) => _time = newDate,
                    initialDateTime: _time,
                    use24hFormat: false,
                    minuteInterval: 1,
                    mode: CupertinoDatePickerMode.time,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              context.l10n.kitWorkDetails,
              style: TextStyle(
                color: TColor.black,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            IconTitleNextRow(
              icon: "assets/kit/img/choose_workout.png",
              title: context.l10n.kitWorkChooseWorkout,
              time: _exercise?.displayName ?? widget.item?.exerciseName ?? context.l10n.schedNotChosen,
              color: TColor.lightGray,
              onPressed: _chooseExercise,
            ),
            const SizedBox(height: 10),
            IconTitleNextRow(
              icon: "assets/kit/img/difficulity.png",
              title: context.l10n.kitWorkDifficulty,
              time: _diffLabel(_difficulty),
              color: TColor.lightGray,
              onPressed: () async {
                final v = await _chooseOne<String>([
                  'easy',
                  'medium',
                  'hard',
                ], _diffLabel);
                if (v != null) setState(() => _difficulty = v);
              },
            ),
            const SizedBox(height: 10),
            IconTitleNextRow(
              icon: "assets/kit/img/repetitions.png",
              title: context.l10n.schedReps,
              time: '$_reps',
              color: TColor.lightGray,
              onPressed: () async {
                final v = await _chooseOne<int>([
                  for (var i = 1; i <= 50; i++) i,
                ], (i) => '$i');
                if (v != null) setState(() => _reps = v);
              },
            ),
            const SizedBox(height: 10),
            IconTitleNextRow(
              icon: "assets/kit/img/repetitions.png",
              title: context.l10n.schedSets,
              time: '$_sets',
              color: TColor.lightGray,
              onPressed: () async {
                final v = await _chooseOne<int>([
                  for (var i = 1; i <= 20; i++) i,
                ], (i) => '$i');
                if (v != null) setState(() => _sets = v);
              },
            ),
            const SizedBox(height: 10),
            IconTitleNextRow(
              icon: "assets/kit/img/bell.png",
              title: context.l10n.kitActRemind,
              time: _remind ? context.l10n.kitActOn : context.l10n.kitActOff,
              color: TColor.lightGray,
              onPressed: () => setState(() => _remind = !_remind),
            ),
            Spacer(),
            RoundButton(title: context.l10n.kitWorkSave, onPressed: _save),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
