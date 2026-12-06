import 'dart:async';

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
  Map<String, String> _exerciseNames = {};
  HomeDaily _daily = const HomeDaily();
  List<HomeDaily?> _history = List.filled(7, null);
  bool _loading = true, _failed = false, _dailyFailed = false;
  bool _showDemoMetrics = false;
  DateTime _day = DateTime.now();
  String tr(String vi, String en) =>
      Localizations.localeOf(context).languageCode == 'vi' ? vi : en;

  @override
  void initState() {
    super.initState();
    ProfileStore.profile.addListener(_onProfile);
    SleepStore.entries.addListener(_onProfile);
    ApiService.workoutsChanged.addListener(_refreshWorkouts);
    _load();
  }

  void _onProfile() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ProfileStore.profile.removeListener(_onProfile);
    SleepStore.entries.removeListener(_onProfile);
    ApiService.workoutsChanged.removeListener(_refreshWorkouts);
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
          logs = newestFirst(await (widget.loadLogs ?? ApiService.getWorkouts)());
        } catch (_) {
          failed = true;
        }
      }(),
      () async {
        try {
          names = await (widget.loadNames ?? loadExerciseNames)();
        } catch (_) {
          // IDs remain available when the catalog cannot be read.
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
      _exerciseNames = names;
      _daily = daily;
      _day = day;
      _history[6] = daily;
      _loading = false;
      _failed = failed;
      _dailyFailed = dailyFailed;
    });
    unawaited(_loadHistory(day, uid));
  }

  Future<void> _refreshWorkouts() async {
    try {
      final logs = newestFirst(await (widget.loadLogs ?? ApiService.getWorkouts)());
      if (mounted) setState(() => _logs = logs);
    } catch (_) {
      // Keep the last chart values while the backend is unavailable.
    }
  }

  Future<void> _loadHistory(DateTime day, String? uid) async {
    if (widget.loadDaily != null) return;
    final history = await Future.wait<HomeDaily?>([
      for (var i = 6; i > 0; i--)
        () async {
          try {
            return await HomeRepository.load(DateTime(day.year, day.month, day.day - i));
          } catch (_) {
            return null;
          }
        }(),
    ]);
    if (!mounted || Session.userId != uid || !dayOf(_day).isAtSameMomentAs(dayOf(day))) return;
    setState(() {
      _history = [...history, _daily];
    });
  }

  Future<void> _edit({bool chooseDate = false}) async {
    if (_dailyFailed) {
      await _load();
      if (_dailyFailed || !mounted) return;
    }
    final today = dayOf(DateTime.now());
    final picked = chooseDate
        ? await showDatePicker(
            context: context,
            initialDate: today,
            firstDate: today.subtract(const Duration(days: 30)),
            lastDate: today,
          )
        : today;
    if (picked == null || !mounted) return;
    final day = dayOf(picked);
    HomeDaily existing;
    try {
      existing = day == dayOf(_day) ? _daily : await HomeRepository.load(day);
    } catch (_) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(tr('Không tải được số liệu ngày này. Kiểm tra kết nối và thử lại.',
              'Could not load this day’s data. Check connection and retry.')),
          actions: [TextButton(onPressed: () => Navigator.pop(context),
              child: Text(tr('Đóng', 'Close')))],
        ),
      );
      return;
    }
    if (!mounted) return;
    final values = [
      existing.waterMl,
      existing.sleepMinutes,
      existing.heartRate,
      existing.caloriesBurned,
      existing.waterTargetMl,
      existing.workoutTargetMinutes,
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
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(tr('Ghi số liệu ngày ${day.day}/${day.month}/${day.year}',
              'Record data for ${day.day}/${day.month}/${day.year}')),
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
                        setState(() {
                          if (day == dayOf(_day)) _daily = data;
                          final index = day.difference(dayOf(_day)).inDays + 6;
                          if (index >= 0 && index < _history.length) {
                            _history[index] = data;
                          }
                        });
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

  @override
  Widget build(BuildContext context) {
    final profile = ProfileStore.profile.value;
    final sleepWeek = SleepStore.lastWeek(SleepStore.entries.value, _day);
    const demoSleepWeek = [420, 450, 435, 465, 440, 455, 445];
    final displayDaily = _showDemoMetrics
        ? HomeDaily(
            waterMl: 1800,
            sleepMinutes: demoSleepWeek.last,
            caloriesBurned: 320,
            waterTargetMl: _daily.waterTargetMl,
            workoutTargetMinutes: _daily.workoutTargetMinutes,
          )
        : _daily;
    final sleepMinutes = displayDaily.sleepMinutes ?? sleepWeek.last;
    final bmi = profile.bmi;
    final heart = _daily.heartRate;
    final reps = dailyReps(_logs, _day);
    final maxReps = reps.fold<int>(0, (a, b) => a > b ? a : b);
    return Scaffold(
      backgroundColor: TColor.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(15, 12, 15, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      ProfileAvatar(path: profile.avatarPath, size: 42),
                      const SizedBox(width: 10),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('Chào mừng trở lại,', 'Welcome back,'),
                              style: TextStyle(color: TColor.gray, fontSize: 12)),
                          Text(profile.name.isEmpty ? context.l10n.profNoName : profile.name,
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: TColor.black, fontSize: 20,
                                  fontWeight: FontWeight.w700)),
                        ],
                      )),
                      IconButton(
                        tooltip: tr('Thông báo', 'Notifications'),
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const NotificationView())),
                        icon: const Icon(Icons.notifications_outlined),
                      ),
                      IconButton(
                        tooltip: tr('Tải lại', 'Refresh'),
                        onPressed: _loading ? null : _load,
                        icon: const Icon(Icons.refresh),
                      ),
                    ]),
                    if (_loading) const LinearProgressIndicator(),
                    if (_failed)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(tr('Không tải được một phần dữ liệu. Kéo xuống để thử lại.',
                            'Some data could not be loaded. Pull down to retry.'),
                            style: const TextStyle(color: Colors.red)),
                      ),
                    if (Session.isGuest)
                      Text(tr('Dữ liệu khách chỉ lưu trên máy.',
                          'Guest data is stored on this device.'),
                          style: TextStyle(color: TColor.gray, fontSize: 11)),
                    const SizedBox(height: 16),
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: TColor.primaryG),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Stack(children: [
                        Positioned.fill(child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: Image.asset('assets/kit/img/bg_dots.png',
                              fit: BoxFit.cover, opacity: const AlwaysStoppedAnimation(.35)),
                        )),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(children: [
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('BMI (Body Mass Index)',
                                    style: TextStyle(color: Colors.white,
                                        fontSize: 14, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(bmi == null
                                    ? tr('Chưa có số đo', 'Measurements unavailable')
                                    : tr('Chỉ số cơ thể của bạn', 'Your body mass index'),
                                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 16),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    backgroundColor: TColor.secondaryColor1,
                                    foregroundColor: Colors.white,
                                    shape: const StadiumBorder(),
                                  ),
                                  onPressed: () => Navigator.push(context,
                                      MaterialPageRoute(builder: (_) => const PersonalPlanView())),
                                  child: Text(tr('Xem thêm', 'View more')),
                                ),
                              ],
                            )),
                            SizedBox(width: 105, height: 105,
                              child: PieChart(PieChartData(
                                startDegreeOffset: 250,
                                sectionsSpace: 1,
                                centerSpaceRadius: 0,
                                sections: [
                                  PieChartSectionData(
                                    color: TColor.secondaryColor1,
                                    value: bmi == null ? 0 : bmi.clamp(0, 40),
                                    radius: 50, title: '',
                                    badgeWidget: Text(bmi?.toStringAsFixed(1) ?? '—',
                                        style: const TextStyle(color: Colors.white,
                                            fontSize: 12, fontWeight: FontWeight.w700)),
                                  ),
                                  PieChartSectionData(color: Colors.white,
                                      value: bmi == null ? 40 : (40 - bmi).clamp(0, 40),
                                      radius: 42, title: ''),
                                ],
                              )),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    Material(
                      color: TColor.primaryColor2.withValues(alpha: .22),
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        title: Text(tr('Mục tiêu hôm nay', 'Today target'),
                            style: TextStyle(color: TColor.black,
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        subtitle: Text(PersonalPlanStore.current == null
                            ? tr('Tạo kế hoạch tập, ăn và ngủ',
                                'Create your workout, meal and sleep plan')
                            : tr('${PersonalPlanStore.current!.weekdays.length} ngày tập/tuần · ${PersonalPlanStore.current!.minutesPerSession} phút/buổi',
                                '${PersonalPlanStore.current!.weekdays.length} workout days/week · ${PersonalPlanStore.current!.minutesPerSession} min/session')),
                        trailing: Icon(Icons.chevron_right, color: TColor.primaryColor1),
                        onTap: () async {
                          await Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const PersonalPlanView()));
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(tr('Tình trạng hoạt động', 'Activity status'),
                        style: TextStyle(color: TColor.black,
                            fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Container(
                      height: 155,
                      decoration: BoxDecoration(
                        color: TColor.primaryColor2.withValues(alpha: .25),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Stack(children: [
                        Positioned.fill(child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 48, 8, 4),
                          child: LineChart(LineChartData(
                            minX: 0, maxX: 6, minY: 0, maxY: 140,
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            gridData: const FlGridData(show: false),
                            lineBarsData: [LineChartBarData(
                              spots: [
                                for (var i = 0; i < 7; i++)
                                  FlSpot(i.toDouble(),
                                      (_history[i]?.heartRate ?? 0).toDouble()),
                              ],
                              isCurved: false, barWidth: 3,
                              dotData: const FlDotData(show: false),
                              gradient: LinearGradient(colors: TColor.primaryG),
                              belowBarData: BarAreaData(show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    TColor.primaryColor2.withValues(alpha: .4),
                                    TColor.primaryColor1.withValues(alpha: .03),
                                  ],
                                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                                )),
                            )],
                          )),
                        )),
                        Positioned(top: 18, left: 20, child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Nhịp tim', 'Heart rate'),
                                style: TextStyle(color: TColor.black,
                                    fontWeight: FontWeight.w700)),
                            Text(heart == null ? tr('Chưa ghi nhận', 'No record') : '$heart BPM',
                                style: TextStyle(color: TColor.primaryColor1,
                                    fontSize: 20, fontWeight: FontWeight.w700)),
                          ],
                        )),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    Row(children: [
                      Expanded(child: Text(tr('Chỉ số của tôi', 'My metrics'),
                          style: TextStyle(color: TColor.black, fontSize: 17,
                              fontWeight: FontWeight.w700))),
                      TextButton(
                        onPressed: _loading ? null : () => _edit(chooseDate: true),
                        child: Text(tr('Chọn ngày', 'Choose day')),
                      ),
                      TextButton(
                        onPressed: _loading ? null : _edit,
                        child: Text(tr('Ghi hôm nay', 'Record today')),
                      ),
                    ]),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => setState(() => _showDemoMetrics = !_showDemoMetrics),
                        icon: Icon(_showDemoMetrics ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            size: 18),
                        label: Text(_showDemoMetrics
                            ? tr('Ẩn dữ liệu thử', 'Hide sample data')
                            : tr('Xem dữ liệu thử', 'Preview sample data')),
                      ),
                    ),
                    if (_showDemoMetrics)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          tr('Số liệu minh họa để thử giao diện; chưa lưu vào tài khoản.',
                              'Sample values for testing the UI; not saved to your account.'),
                          style: TextStyle(color: TColor.gray, fontSize: 11),
                        ),
                      ),
                    SizedBox(
                      height: 330,
                      child: Row(children: [
                        Expanded(child: Container(
                          padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
                          decoration: BoxDecoration(
                            color: TColor.card,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3)],
                          ),
                          child: Row(children: [
                            SizedBox(width: 22, height: double.infinity,
                              child: RotatedBox(quarterTurns: 3,
                                child: LinearProgressIndicator(
                                  value: ((displayDaily.waterMl ?? 0) /
                                      displayDaily.waterTargetMl.clamp(1, 20000)).clamp(0.0, 1.0),
                                  backgroundColor: TColor.lightGray,
                                  color: TColor.primaryColor1,
                                  borderRadius: BorderRadius.circular(12),
                                )),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tr('Nước uống', 'Water intake'),
                                    style: TextStyle(color: TColor.black,
                                        fontSize: 12, fontWeight: FontWeight.w700)),
                                Text(displayDaily.waterMl == null ? '—' :
                                    '${(displayDaily.waterMl! / 1000).toStringAsFixed(1)} L',
                                    style: TextStyle(color: TColor.primaryColor1,
                                        fontSize: 18, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 10),
                                Text(tr('Mục tiêu', 'Target'),
                                    style: TextStyle(color: TColor.gray, fontSize: 11)),
                                Text('${displayDaily.waterTargetMl} ml',
                                    style: TextStyle(color: TColor.black,
                                        fontWeight: FontWeight.w600)),
                                const Spacer(),
                                Text(_showDemoMetrics
                                    ? tr('Dữ liệu thử', 'Sample data')
                                    : tr('Đã ghi hôm nay', 'Recorded today'),
                                    style: TextStyle(color: TColor.gray, fontSize: 11)),
                                Text(displayDaily.waterMl == null
                                    ? tr('Chưa ghi nhận', 'No record')
                                    : '${displayDaily.waterMl} ml',
                                    style: TextStyle(color: TColor.secondaryColor1,
                                        fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            )),
                          ]),
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: Column(children: [
                          Expanded(child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: TColor.card,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3)],
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tr('Giấc ngủ', 'Sleep'),
                                    style: TextStyle(color: TColor.black,
                                        fontSize: 12, fontWeight: FontWeight.w700)),
                                Text(sleepMinutes == null ? '—' :
                                    '${sleepMinutes ~/ 60}h ${sleepMinutes % 60}m',
                                    style: TextStyle(color: TColor.primaryColor1,
                                        fontSize: 16, fontWeight: FontWeight.w700)),
                                const Spacer(),
                                SizedBox(height: 45, child: LineChart(LineChartData(
                                  minX: 0, maxX: 6, minY: 0, maxY: 12,
                                  titlesData: const FlTitlesData(show: false),
                                  gridData: const FlGridData(show: false),
                                  borderData: FlBorderData(show: false),
                                  lineBarsData: [LineChartBarData(
                                    spots: _showDemoMetrics
                                        ? [for (var i = 0; i < 7; i++)
                                            FlSpot(i.toDouble(), demoSleepWeek[i] / 60)]
                                        : [for (var i = 0; i < 7; i++)
                                            if (_history[i]?.sleepMinutes != null || sleepWeek[i] != null)
                                              FlSpot(i.toDouble(),
                                                ((_history[i]?.sleepMinutes ?? sleepWeek[i]!) / 60)
                                                    .toDouble())],
                                    isCurved: true, barWidth: 2,
                                    dotData: const FlDotData(show: false),
                                    gradient: LinearGradient(colors: TColor.primaryG),
                                  )],
                                ))),
                              ],
                            ),
                          )),
                          const SizedBox(height: 12),
                          Expanded(child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: TColor.card,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3)],
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tr('Calo', 'Calories'),
                                    style: TextStyle(color: TColor.black,
                                        fontSize: 12, fontWeight: FontWeight.w700)),
                                Text(displayDaily.caloriesBurned == null ? '—' :
                                    '${displayDaily.caloriesBurned} kcal',
                                    style: TextStyle(color: TColor.primaryColor1,
                                        fontSize: 16, fontWeight: FontWeight.w700)),
                                const Spacer(),
                                Align(alignment: Alignment.center, child: SizedBox(
                                  width: 65, height: 65,
                                  child: Stack(alignment: Alignment.center, children: [
                                    SizedBox.expand(child: CircularProgressIndicator(
                                      value: ((displayDaily.caloriesBurned ?? 0) / 500).clamp(0, 1),
                                      strokeWidth: 8,
                                      backgroundColor: TColor.lightGray,
                                      color: TColor.secondaryColor1,
                                    )),
                                    const Icon(Icons.local_fire_department,
                                        color: Color(0xffC58BF2), size: 22),
                                  ]),
                                )),
                              ],
                            ),
                          )),
                        ])),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    Text(tr('Tiến độ tập luyện', 'Workout progress'),
                        style: TextStyle(color: TColor.black, fontSize: 17,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Container(
                      height: 185,
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                      decoration: BoxDecoration(
                        color: TColor.card,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: BarChart(BarChartData(
                        minY: 0,
                        maxY: (maxReps == 0 ? 1 : maxReps * 1.2).toDouble(),
                        alignment: BarChartAlignment.spaceAround,
                        gridData: FlGridData(
                          show: true, drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: TColor.gray.withValues(alpha: .12),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(sideTitles: SideTitles(
                            showTitles: true, reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index > 6) return const SizedBox.shrink();
                              return SideTitleWidget(meta: meta, child: Text(
                                '${DateTime(_day.year, _day.month, _day.day - 6 + index).day}',
                                style: TextStyle(color: TColor.gray, fontSize: 11),
                              ));
                            },
                          )),
                        ),
                        barGroups: [
                          for (var i = 0; i < 7; i++)
                            BarChartGroupData(x: i, barRods: [
                              BarChartRodData(
                                toY: reps[i].toDouble(),
                                width: 18,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                gradient: LinearGradient(
                                  colors: i.isEven ? TColor.primaryG : TColor.secondaryG,
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                            ]),
                        ],
                      )),
                    ),
                    const SizedBox(height: 20),
                    Row(children: [
                      Expanded(child: Text(tr('Bài tập gần đây', 'Latest workout'),
                          style: TextStyle(color: TColor.black, fontSize: 17,
                              fontWeight: FontWeight.w700))),
                      TextButton(
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const ActivityTrackerView())),
                        child: Text(tr('Xem thêm', 'See more')),
                      ),
                    ]),
                    if (_logs.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(tr('Chưa có buổi tập', 'No workouts yet'),
                            style: TextStyle(color: TColor.gray)),
                      ),
                    for (final log in _logs.take(3))
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: TColor.card,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(children: [
                          Container(
                            width: 54, height: 54,
                            decoration: BoxDecoration(
                              color: TColor.primaryColor2.withValues(alpha: .20),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Image.asset('assets/kit/img/Workout1.png',
                                fit: BoxFit.contain),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_exerciseNames[log.exerciseId] ?? log.exerciseId,
                                  maxLines: 2, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: TColor.black,
                                      fontSize: 13, fontWeight: FontWeight.w700)),
                              Text('${log.totalReps} reps · ${log.durationSec ~/ 60} ${tr('phút', 'min')}',
                                  style: TextStyle(color: TColor.gray, fontSize: 11)),
                            ],
                          )),
                        ]),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
