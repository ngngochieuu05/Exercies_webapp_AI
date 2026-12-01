import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/locale_mode.dart';
import '../../../data/api_service.dart';
import '../../../data/activity_store.dart';
import '../../../data/home_repository.dart';
import '../../../data/personal_plan.dart';
import '../../../data/session.dart';
import '../../../data/user_profile.dart';
import '../../../data/workout_log.dart';
import '../../common/colo_extension.dart';
import '../../common_widget/profile_avatar.dart';
import 'activity_tracker_view.dart';
import 'finished_workout_view.dart';
import 'notification_view.dart';
import '../personal_plan/personal_plan_view.dart';

class HomeView extends StatefulWidget {
  final Future<List<WorkoutLog>> Function()? loadLogs;
  final Future<Map<String, String>> Function()? loadNames;
  final Future<HomeDaily> Function()? loadDaily;
  const HomeView({super.key, this.loadLogs, this.loadNames, this.loadDaily});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  List<WorkoutLog> _logs = [];
  Map<String, String> _names = {};
  HomeDaily _daily = const HomeDaily();
  bool _loading = true, _failed = false, _dailyFailed = false;
  DateTime _day = DateTime.now();
  String tr(String vi, String en) =>
      Localizations.localeOf(context).languageCode == 'vi' ? vi : en;

  @override
  void initState() {
    super.initState();
    ProfileStore.profile.addListener(_onProfile);
    SleepStore.entries.addListener(_onProfile);
    _load();
  }

  void _onProfile() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ProfileStore.profile.removeListener(_onProfile);
    SleepStore.entries.removeListener(_onProfile);
    super.dispose();
  }

  Future<void> _load() async {
    final uid = Session.userId;
    final day = DateTime.now();
    if (mounted) {
      setState(() {
        _loading = true;
        _failed = false;
        _dailyFailed = false;
      });
    }
    var failed = false, dailyFailed = false;
    List<WorkoutLog> logs = [];
    Map<String, String> names = {};
    HomeDaily daily = const HomeDaily();
    await Future.wait([
      if (widget.loadLogs == null)
        SleepStore.load().catchError((Object _) {
          failed = true;
        }),
      () async {
        try {
          names = await (widget.loadNames ?? loadExerciseNames)();
        } catch (_) {}
      }(),
      () async {
        try {
          logs = newestFirst(
            await (widget.loadLogs ?? ApiService.getWorkouts)(),
          );
        } catch (_) {
          failed = true;
        }
      }(),
      () async {
        try {
          daily = await (widget.loadDaily?.call() ?? HomeRepository.load(day));
        } catch (_) {
          failed = dailyFailed = true;
        }
      }(),
      if (widget.loadLogs == null && uid != null) ProfileStore.load(uid),
    ]);
    if (!mounted || Session.userId != uid) return;
    setState(() {
      _logs = logs;
      _names = names;
      _daily = daily;
      _day = day;
      _loading = false;
      _failed = failed;
      _dailyFailed = dailyFailed;
    });
  }

  Future<void> _edit() async {
    if (_dailyFailed) {
      await _load();
      return;
    }
    final values = [
      _daily.waterMl,
      _daily.sleepMinutes,
      _daily.heartRate,
      _daily.caloriesBurned,
      _daily.waterTargetMl,
      _daily.workoutTargetMinutes,
    ];
    final controllers = [
      for (final v in values) TextEditingController(text: v?.toString() ?? ''),
    ];
    final labels = [
      tr('Nước đã uống (ml)', 'Water consumed (ml)'),
      tr('Giấc ngủ đã ghi (phút)', 'Recorded sleep (minutes)'),
      tr('Nhịp tim đã đo (BPM)', 'Measured heart rate (BPM)'),
      tr('Calo tiêu hao đã ghi (kcal)', 'Recorded burned calories (kcal)'),
      tr('Mục tiêu nước (ml)', 'Water target (ml)'),
      tr('Mục tiêu tập (phút)', 'Workout target (minutes)'),
    ];
    final limits = [
      (0, 20000),
      (0, 1440),
      (20, 250),
      (0, 20000),
      (100, 20000),
      (1, 1440),
    ];
    final form = GlobalKey<FormState>();
    bool saving = false;
    String? error;
    final uid = Session.userId;
    final day = _day;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(tr('Ghi số liệu hôm nay', 'Record today’s measurements')),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tr(
                        'Để trống nếu chưa đo. Các giá trị do bạn nhập, không phải dữ liệu cảm biến.',
                        'Leave unknown measurements blank. These are manually recorded, not sensor readings.',
                      ),
                    ),
                    for (var i = 0; i < controllers.length; i++)
                      TextFormField(
                        controller: controllers[i],
                        enabled: !saving,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: labels[i]),
                        validator: (s) {
                          if ((s ?? '').trim().isEmpty && i < 4) return null;
                          final n = int.tryParse(s?.trim() ?? '');
                          return n == null ||
                                  n < limits[i].$1 ||
                                  n > limits[i].$2
                              ? '${limits[i].$1} – ${limits[i].$2}'
                              : null;
                        },
                      ),
                    if (error != null)
                      Text(error!, style: const TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(context),
              child: Text(tr('Hủy', 'Cancel')),
            ),
            TextButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!form.currentState!.validate()) return;
                      update(() {
                        saving = true;
                        error = null;
                      });
                      final v = controllers
                          .map((c) => int.tryParse(c.text.trim()))
                          .toList();
                      final data = HomeDaily(
                        waterMl: v[0],
                        sleepMinutes: v[1],
                        heartRate: v[2],
                        caloriesBurned: v[3],
                        waterTargetMl: v[4]!,
                        workoutTargetMinutes: v[5]!,
                      );
                      try {
                        if (Session.userId != uid) {
                          throw StateError('Account changed');
                        }
                        await HomeRepository.save(day, data);
                        if (!mounted || Session.userId != uid) return;
                        setState(() => _daily = data);
                        if (context.mounted) Navigator.pop(context);
                      } catch (_) {
                        if (context.mounted) {
                          update(() {
                            saving = false;
                            error = tr(
                              'Chưa lưu được. Kiểm tra kết nối và thử lại.',
                              'Could not save. Check connection and retry.',
                            );
                          });
                        }
                      }
                    },
              child: Text(
                saving ? tr('Đang lưu…', 'Saving…') : tr('Lưu', 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
    // Dialog route finishes its exit transition before disposing input controllers.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (final c in controllers) {
      c.dispose();
    }
  }

  Widget _card(String title, String value, {String? subtitle}) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: TColor.primaryColor2.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: TColor.gray)),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: TColor.black,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null)
          Text(subtitle, style: TextStyle(color: TColor.gray)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final profile = ProfileStore.profile.value;
    final todayLogs = _logs.where(
      (l) =>
          HomeRepository.dayKey(l.completedAt!) == HomeRepository.dayKey(_day),
    );
    final minutes = todayLogs.fold<int>(0, (n, l) => n + l.durationSec) ~/ 60;
    final reps = dailyReps(_logs, _day);
    // Trục Y chia theo bước "tròn" (<= 5 khoảng) và trần là bội của bước, để nhãn không chồng nhau.
    final repsPeak = reps.fold<int>(0, (m, v) => v > m ? v : m);
    final repsStep = [1, 2, 5, 10, 20, 25, 50, 100, 200, 500, 1000]
        .firstWhere((s) => repsPeak <= s * 5, orElse: () => 2000)
        .toDouble();
    final repsTop = ((repsPeak / repsStep).ceil() * repsStep).clamp(repsStep * 4, double.infinity).toDouble();
    final sleep =
        SleepStore.entries.value
            .where((e) => dayOf(e.date) == dayOf(_day))
            .firstOrNull
            ?.minutes ??
        _daily.sleepMinutes;
    final missing = tr('Chưa ghi nhận', 'Not recorded');
    return Scaffold(
      backgroundColor: TColor.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ProfileAvatar(path: profile.avatarPath, size: 45),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.kitHomeWelcomeBack,
                            style: TextStyle(color: TColor.gray),
                          ),
                          Text(
                            profile.name.isEmpty
                                ? context.l10n.profNoName
                                : profile.name,
                            style: TextStyle(
                              color: TColor.black,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationView(),
                        ),
                      ),
                      icon: const Icon(Icons.notifications_outlined),
                    ),
                    IconButton(
                      onPressed: _loading ? null : _load,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_loading) const LinearProgressIndicator(),
                if (Session.isGuest)
                  Text(
                    tr(
                      'Chế độ khách: số liệu hôm nay chỉ lưu trên máy.',
                      'Guest mode: daily measurements are stored on this device.',
                    ),
                  ),
                if (_failed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      tr(
                        'Không tải được một phần dữ liệu. Kéo xuống để thử lại.',
                        'Some data could not be loaded. Pull down to retry.',
                      ),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                Card(
                  color: TColor.card,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(Icons.calendar_month_outlined, color: TColor.primaryColor1),
                    title: Text(tr('Kế hoạch của tôi', 'My plan'),
                        style: TextStyle(color: TColor.black, fontWeight: FontWeight.w700)),
                    subtitle: Text(PersonalPlanStore.current == null
                        ? tr('Tạo gợi ý tập luyện, bữa ăn và giấc ngủ', 'Create workout, meal and sleep suggestions')
                        : tr('${PersonalPlanStore.current!.weekdays.length} ngày tập/tuần · ${PersonalPlanStore.current!.minutesPerSession} phút/buổi',
                            '${PersonalPlanStore.current!.weekdays.length} workout days/week · ${PersonalPlanStore.current!.minutesPerSession} min/session')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => const PersonalPlanView()));
                      if (mounted) setState(() {});
                    },
                  ),
                ),
                _card(
                  context.l10n.kitHomeBmi,
                  profile.bmi?.toStringAsFixed(1) ?? missing,
                  subtitle:
                      '${profile.heightCm?.toStringAsFixed(1) ?? "—"} cm · ${profile.weightKg?.toStringAsFixed(1) ?? "—"} kg',
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.kitHomeTodayTarget,
                        style: TextStyle(
                          color: TColor.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loading ? null : _edit,
                      child: Text(tr('Ghi số liệu', 'Record data')),
                    ),
                  ],
                ),
                _card(
                  tr('Tập luyện hôm nay', 'Today’s workout'),
                  '$minutes / ${_daily.workoutTargetMinutes} ${tr("phút", "min")}',
                  subtitle: tr(
                    'Mục tiêu có thể chỉnh trong Ghi số liệu',
                    'Edit your target in Record data',
                  ),
                ),
                _card(
                  tr('Nước uống', 'Water'),
                  _daily.waterMl == null
                      ? missing
                      : '${_daily.waterMl} / ${_daily.waterTargetMl} ml',
                ),
                _card(
                  tr(
                    'Nhịp tim đã đo (nhập tay)',
                    'Measured heart rate (manual)',
                  ),
                  _daily.heartRate == null
                      ? missing
                      : '${_daily.heartRate} BPM',
                ),
                _card(
                  tr('Giấc ngủ đã ghi', 'Recorded sleep'),
                  sleep == null ? missing : '${sleep ~/ 60}h ${sleep % 60}m',
                ),
                _card(
                  tr('Calo tiêu hao đã ghi', 'Recorded burned calories'),
                  _daily.caloriesBurned == null
                      ? missing
                      : '${_daily.caloriesBurned} kcal',
                ),
                Text(
                  tr('Số rep trong 7 ngày gần nhất', 'Reps in the last 7 days'),
                  style: TextStyle(
                    color: TColor.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 160,
                  child: BarChart(
                    BarChartData(
                      minY: 0,
                      maxY: repsTop,
                      alignment: BarChartAlignment.spaceAround,
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: repsStep,
                        getDrawingHorizontalLine: (_) =>
                            FlLine(color: TColor.lightGray, strokeWidth: 1),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            interval: repsStep,
                            getTitlesWidget: (value, meta) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                '${value.toInt()}',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: TColor.gray,
                                ),
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final d = DateTime(
                                _day.year,
                                _day.month,
                                _day.day - 6 + value.toInt(),
                              );
                              return Text(
                                '${d.day}/${d.month}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: TColor.gray,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < reps.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: reps[i].toDouble(),
                                gradient: LinearGradient(
                                  colors: TColor.primaryG,
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                width: 16,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                // Thanh nền mờ để ngày chưa tập vẫn thấy cột trống.
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: repsTop,
                                  color: TColor.lightGray,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.kitHomeLatestWorkout,
                        style: TextStyle(
                          color: TColor.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ActivityTrackerView(
                            loadLogs: widget.loadLogs,
                            loadNames: widget.loadNames,
                          ),
                        ),
                      ),
                      child: Text(context.l10n.kitHomeSeeMore),
                    ),
                  ],
                ),
                if (_logs.isEmpty && !_loading)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(context.l10n.actNoWorkout),
                  ),
                for (final log in _logs.take(3))
                  ListTile(
                    title: Text(_names[log.exerciseId] ?? log.exerciseId),
                    subtitle: Text(
                      '${context.l10n.actSetsReps(log.sets, log.reps)} | ${agoText(context.l10n, log.completedAt!, DateTime.now())}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FinishedWorkoutView(
                          log: log,
                          loadNames: widget.loadNames,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
