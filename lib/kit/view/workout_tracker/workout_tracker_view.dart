import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:exercies_app_vlm/kit/view/workout_tracker/workour_detail_view.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/data/api_service.dart';
import 'package:exercies_app_vlm/data/exercise_repository.dart';
import 'package:exercies_app_vlm/data/workout_log.dart';
import 'package:exercies_app_vlm/data/workout_program.dart';
import 'package:exercies_app_vlm/features/schedule/schedule_repository.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/common.dart';
import '../../common_widget/countdown_sheet.dart';
import '../../common_widget/round_button.dart';
import '../../common_widget/upcoming_workout_row.dart';
import '../../common_widget/what_train_row.dart';
import 'workout_schedule_view.dart';
import 'video_library_view.dart';
import 'video_exercise_list_view.dart';

class WorkoutTrackerView extends StatefulWidget {
  const WorkoutTrackerView({super.key});

  @override
  State<WorkoutTrackerView> createState() => _WorkoutTrackerViewState();
}

class _WorkoutTrackerViewState extends State<WorkoutTrackerView> {
  final _repo = ScheduleRepository();
  List<ScheduleItem> _sched = [];
  List<WorkoutLog> _logs = [];

  @override
  void initState() {
    super.initState();
    ScheduleRepository.changed.addListener(_loadSched);
    ApiService.workoutsChanged.addListener(_loadLogs);
    _loadSched();
    _loadLogs();
  }

  @override
  void dispose() {
    ScheduleRepository.changed.removeListener(_loadSched);
    ApiService.workoutsChanged.removeListener(_loadLogs);
    super.dispose();
  }

  Future<void> _loadSched() async {
    final l = await _repo.all();
    if (mounted) setState(() => _sched = l);
  }

  Future<void> _loadLogs() async {
    try {
      final logs = await ApiService.getWorkouts();
      if (mounted) setState(() => _logs = logs);
    } catch (_) {
      // Keep the last known chart data if the backend is temporarily unavailable.
    }
  }

  Future<void> _openSchedule() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkoutScheduleView()));
    _loadSched();
  }

  /// 3 lịch chưa xong gần nhất từ giờ trở đi.
  List<ScheduleItem> get _upcoming {
    final now = DateTime.now();
    return ([for (final i in _sched) if (!i.done && i.at.isAfter(now)) i]..sort((a, b) => a.at.compareTo(b.at)))
        .take(3)
        .toList();
  }

  /// Tiến độ lịch tập theo ngày; buổi tập đã lưu cũng tính là hoàn thành.
  /// Ngày không có lịch nhưng có buổi tập được ghi nhận là 100%.
  List<FlSpot> get _weekSpots {
    final now = DateTime.now();
    final sun = DateTime(now.year, now.month, now.day - now.weekday % 7);
    return [
      for (var i = 0; i < 7; i++)
        () {
          final date = sun.add(Duration(days: i));
          final planned = [for (final s in _sched) if (sameDay(s.at, date)) s];
          final completedIds = {
            for (final log in _logs)
              if (log.completedAt != null && sameDay(log.completedAt!, date)) log.exerciseId,
          };
          final done = planned.where((s) => s.done || completedIds.contains(s.exerciseId)).length;
          final progress = planned.isEmpty
              ? (completedIds.isEmpty ? 0.0 : 100.0)
              : done * 100.0 / planned.length;
          return FlSpot(i + 1.0, progress);
        }(),
    ];
  }

  Future<void> _toggleRemind(ScheduleItem it, bool on) async {
    final n = it.copyWith(remind: on);
    await _repo.update(n);
    if (mounted) await syncWorkoutReminder(context, n);
    _loadSched();
  }

  late Future<List<WorkoutProgram>> _programs = ExerciseRepository.instance.programs();

  String _title(ProgramKind k) {
    final l = context.l10n;
    return switch (k) {
      ProgramKind.fullbody => l.kitWorkFullbody,
      ProgramKind.upper => l.kitWorkUpperbodyWorkout,
      ProgramKind.lower => l.kitWorkLowerbodyWorkout,
      ProgramKind.abs => l.kitWorkAbWorkout,
    };
  }

  Widget _programList() => FutureBuilder<List<WorkoutProgram>>(
        future: _programs,
        builder: (context, snap) {
          final l = context.l10n;
          if (snap.connectionState != ConnectionState.done) {
            return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
          }
          if (snap.hasError) {
            return Column(children: [
              Text(l.progLoadError, style: TextStyle(color: TColor.gray)),
              TextButton(
                onPressed: () => setState(() => _programs = ExerciseRepository.instance.programs()),
                child: Text(l.progRetry),
              ),
            ]);
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l.progEmpty)));
          }
          return ListView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: list.length,
            itemBuilder: (context, index) {
              final p = list[index];
              final wObj = {
                "image": "assets/kit/img/what_${index % 3 + 1}.png",
                "title": _title(p.kind),
                "exercises": l.kitWorkExercisesCount(p.exercises.length),
                "time": l.kitWorkMinsShort(p.minutes),
              };
              void open() => Navigator.push(
                  context, MaterialPageRoute(builder: (context) => WorkoutDetailView(program: p)));
              return InkWell(onTap: open, child: WhatTrainRow(wObj: wObj, onPressed: open));
            },
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return Container(
      decoration:
          BoxDecoration(gradient: LinearGradient(colors: TColor.primaryG)),
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              elevation: 0,
              // pinned: true,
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
                      borderRadius: BorderRadius.circular(10)),
                  child: Image.asset(
                    "assets/kit/img/black_btn.png",
                    width: 15,
                    height: 15,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              title: Text(
                context.l10n.kitWorkTrackerTitle,
                style: TextStyle(
                    color: TColor.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700),
              ),
              actions: [
                PopupMenuButton<int>(
                  onSelected: (v) => v == 0 ? _openSchedule() : showCountdownSheet(context),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 0, child: Text(context.l10n.kitWorkScheduleTitle)),
                    PopupMenuItem(value: 1, child: Text(context.l10n.kitActTimerTitle)),
                  ],
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    height: 40,
                    width: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: TColor.lightGray,
                        borderRadius: BorderRadius.circular(10)),
                    child: Image.asset(
                      "assets/kit/img/more_btn.png",
                      width: 15,
                      height: 15,
                      fit: BoxFit.contain,
                    ),
                  ),
                )
              ],
            ),
            SliverAppBar(
              backgroundColor: Colors.transparent,
              centerTitle: true,
              elevation: 0,
              leadingWidth: 0,
              leading: const SizedBox(),
              expandedHeight: media.width * 0.5,
              flexibleSpace: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                height: media.width * 0.5,
                width: double.maxFinite,
                child: LineChart(
                  LineChartData(
                    lineTouchData: LineTouchData(
                      enabled: true,
                      handleBuiltInTouches: false,
                      touchCallback:
                          (FlTouchEvent event, LineTouchResponse? response) {
                        if (response == null || response.lineBarSpots == null) {
                          return;
                        }
                        // if (event is FlTapUpEvent) {
                        //   final spotIndex =
                        //       response.lineBarSpots!.first.spotIndex;
                        //   showingTooltipOnSpots.clear();
                        //   setState(() {
                        //     showingTooltipOnSpots.add(spotIndex);
                        //   });
                        // }
                      },
                      mouseCursorResolver:
                          (FlTouchEvent event, LineTouchResponse? response) {
                        if (response == null || response.lineBarSpots == null) {
                          return SystemMouseCursors.basic;
                        }
                        return SystemMouseCursors.click;
                      },
                      getTouchedSpotIndicator:
                          (LineChartBarData barData, List<int> spotIndexes) {
                        return spotIndexes.map((index) {
                          return TouchedSpotIndicatorData(
                            FlLine(
                              color: Colors.transparent,
                            ),
                            FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) =>
                                  FlDotCirclePainter(
                                radius: 3,
                                color: Colors.white,
                                strokeWidth: 3,
                                strokeColor: TColor.secondaryColor1,
                              ),
                            ),
                          );
                        }).toList();
                      },
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => TColor.secondaryColor1,
                        tooltipBorderRadius: BorderRadius.circular(20),
                        getTooltipItems: (List<LineBarSpot> lineBarsSpot) {
                          return lineBarsSpot.map((lineBarSpot) {
                            return LineTooltipItem(
                              '${lineBarSpot.y.round()}%',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    lineBarsData: lineBarsData1,
                    minY: -0.5,
                    maxY: 110,
                    titlesData: FlTitlesData(
                        show: true,
                        leftTitles: AxisTitles(),
                        topTitles: AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: bottomTitles,
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: rightTitles,
                        )),
                    gridData: FlGridData(
                      show: true,
                      drawHorizontalLine: true,
                      horizontalInterval: 25,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.white.withOpacity(0.15),
                          strokeWidth: 2,
                        );
                      },
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ];
        },
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
              color: TColor.white,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25), topRight: Radius.circular(25))),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: 50,
                    height: 4,
                    decoration: BoxDecoration(
                        color: TColor.gray.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(3)),
                  ),
                  SizedBox(
                    height: media.width * 0.05,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 15, horizontal: 15),
                    decoration: BoxDecoration(
                      color: TColor.primaryColor2.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.kitWorkDailySchedule,
                          style: TextStyle(
                              color: TColor.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w700),
                        ),
                        SizedBox(
                          width: 70,
                          height: 25,
                          child: RoundButton(
                            title: context.l10n.kitWorkCheck,
                            type: RoundButtonType.bgGradient,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            onPressed: _openSchedule,
                          ),
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: media.width * 0.05,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.kitWorkUpcoming,
                        style: TextStyle(
                            color: TColor.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w700),
                      ),
                      TextButton(
                        onPressed: _openSchedule,
                        child: Text(
                          context.l10n.kitWorkSeeMore,
                          style: TextStyle(
                              color: TColor.gray,
                              fontSize: 14,
                              fontWeight: FontWeight.w700),
                        ),
                      )
                    ],
                  ),
                  if (_upcoming.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(context.l10n.kitActNoUpcoming, style: TextStyle(color: TColor.gray, fontSize: 12)),
                    ),
                  for (final (i, it) in _upcoming.indexed)
                    InkWell(
                      onTap: _openSchedule,
                      child: UpcomingWorkoutRow(
                        wObj: {
                          "image": "assets/kit/img/Workout${i % 3 + 1}.png",
                          "title": it.exerciseName,
                          "time": "${getDayTitle(dateToString(it.at))}, ${dateToString(it.at, formatStr: "HH:mm")}",
                        },
                        value: it.remind,
                        onChanged: (on) => _toggleRemind(it, on),
                      ),
                    ),
                  SizedBox(
                    height: media.width * 0.05,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.kitWorkWhatTrain,
                        style: TextStyle(
                            color: TColor.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const VideoExerciseListView())),
                          icon: const Icon(Icons.play_circle_outline),
                          label: Text(Localizations.localeOf(context).languageCode == 'vi'
                              ? 'Bài tập có video' : 'Exercises with videos'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const VideoLibraryView())),
                          child: Text(Localizations.localeOf(context).languageCode == 'vi'
                              ? 'Thư viện video' : 'Video library'),
                        ),
                      ],
                    ),
                  ),
                  _programList(),
                  SizedBox(
                    height: media.width * 0.1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  LineTouchData get lineTouchData1 => LineTouchData(
        handleBuiltInTouches: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => Colors.blueGrey.withOpacity(0.8),
        ),
      );

  List<LineChartBarData> get lineBarsData1 => [
        lineChartBarData1_1,
      ];

  LineChartBarData get lineChartBarData1_1 => LineChartBarData(
        isCurved: false,
        color: TColor.white,
        barWidth: 4,
        isStrokeCapRound: true,
        dotData: FlDotData(show: false),
        belowBarData: BarAreaData(show: false),
        spots: _weekSpots,
      );

  SideTitles get rightTitles => SideTitles(
        getTitlesWidget: rightTitleWidgets,
        showTitles: true,
        interval: 20,
        reservedSize: 40,
      );

  Widget rightTitleWidgets(double value, TitleMeta meta) {
    String text;
    switch (value.toInt()) {
      case 0:
        text = '0%';
        break;
      case 20:
        text = '20%';
        break;
      case 40:
        text = '40%';
        break;
      case 60:
        text = '60%';
        break;
      case 80:
        text = '80%';
        break;
      case 100:
        text = '100%';
        break;
      default:
        return Container();
    }

    return Text(text,
        style: TextStyle(
          color: TColor.white,
          fontSize: 12,
        ),
        textAlign: TextAlign.center);
  }

  SideTitles get bottomTitles => SideTitles(
        showTitles: true,
        reservedSize: 32,
        interval: 1,
        getTitlesWidget: bottomTitleWidgets,
      );

  Widget bottomTitleWidgets(double value, TitleMeta meta) {
    var style = TextStyle(
      color: TColor.white,
      fontSize: 12,
    );
    Widget text;
    switch (value.toInt()) {
      case 1:
        text = Text(context.l10n.kitWorkDaySun, style: style);
        break;
      case 2:
        text = Text(context.l10n.kitWorkDayMon, style: style);
        break;
      case 3:
        text = Text(context.l10n.kitWorkDayTue, style: style);
        break;
      case 4:
        text = Text(context.l10n.kitWorkDayWed, style: style);
        break;
      case 5:
        text = Text(context.l10n.kitWorkDayThu, style: style);
        break;
      case 6:
        text = Text(context.l10n.kitWorkDayFri, style: style);
        break;
      case 7:
        text = Text(context.l10n.kitWorkDaySat, style: style);
        break;
      default:
        text = const Text('');
        break;
    }

    return SideTitleWidget(
      meta: meta,
      space: 10,
      child: text,
    );
  }
}
