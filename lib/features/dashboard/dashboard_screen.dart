import 'package:material_ui/material_ui.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/a2ui/a2ui.dart';
import '../../core/locale_mode.dart';
import '../../core/theme.dart';
import '../../core/theme_mode.dart';
import '../../data/api_service.dart';
import '../../data/workout_log.dart';
import '../../ui/ui.dart';
import 'widgets/rep_chart.dart';
import 'widgets/stat_tile.dart';

/// Dashboard tiến độ: tổng quan, biểu đồ rep theo ngày, hoạt động gần đây, rồi A2UI của backend.
class DashboardScreen extends StatefulWidget {
  final Future<List<WorkoutLog>> Function()? loadLogs;
  final Future<Map<String, String>> Function()? loadNames;
  final Future<List<String>> Function()? loadA2ui;
  const DashboardScreen({super.key, this.loadLogs, this.loadNames, this.loadA2ui});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  A2uiSurface surface = A2uiSurface();
  List<WorkoutLog> logs = [];
  Map<String, String> names = {};
  bool loading = true;
  String? error;
  int days = 7;

  @override
  void initState() {
    super.initState();
    localeMode.addListener(load); // đổi ngôn ngữ: tải lại tên bài tập và A2UI
    load();
  }

  @override
  void dispose() {
    localeMode.removeListener(load);
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      logs = await (widget.loadLogs ?? ApiService.getWorkouts)();
      names = await (widget.loadNames ?? loadExerciseNames)().catchError((_) => <String, String>{});
    } catch (e) {
      if (mounted) error = context.l10n.loadWorkoutsError('$e');
    }
    // A2UI là phần phụ: lỗi thì chỉ ẩn mục này.
    try {
      final s = A2uiSurface();
      for (final m in await (widget.loadA2ui ?? ApiService.getDashboardMessages)()) {
        s.process(m);
      }
      surface = s;
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading) {
      body = const Column(children: [SkeletonBox(height: 90), SizedBox(height: 12), SkeletonBox(height: 200)]);
    } else if (error != null) {
      body = StateMessage(text: error!, icon: Icons.cloud_off, isError: true, onRetry: load);
    } else {
      body = _content(context);
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.statsTitle), actions: const [
          LanguageButton(),
          ThemeModeButton(),
        ]),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(padding: const EdgeInsets.all(16), children: [body]),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final f = context.fit;
    final l = context.l10n;
    final today = _day(DateTime.now());
    final from = today.subtract(Duration(days: days - 1));
    final inRange = [
      for (final l in logs)
        if (l.completedAt != null && !_day(l.completedAt!).isBefore(from)) l
    ];
    final dayList = [for (var i = 0; i < days; i++) from.add(Duration(days: i))];
    final perDay = [
      for (final d in dayList) inRange.where((l) => _day(l.completedAt!) == d).fold(0, (a, l) => a + l.totalReps)
    ];
    final minutes = inRange.fold(0, (a, l) => a + l.durationSec) ~/ 60;
    final recent = logs.take(10).toList();
    Widget title(String t) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Text(t, style: TextStyle(color: f.text, fontSize: 16, fontWeight: FontWeight.w800)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        NeonChip(label: l.days7, selected: days == 7, onTap: () => setState(() => days = 7)),
        const SizedBox(width: 8),
        NeonChip(label: l.days30, selected: days == 30, onTap: () => setState(() => days = 30)),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: StatTile(icon: LucideIcons.dumbbell, value: '${inRange.length}', label: l.statSessions)),
        const SizedBox(width: 8),
        Expanded(child: StatTile(icon: LucideIcons.flame, value: '${perDay.fold(0, (a, b) => a + b)}', label: l.statReps)),
        const SizedBox(width: 8),
        Expanded(child: StatTile(icon: LucideIcons.timer, value: '$minutes', label: l.statMinutes)),
      ]),
      title(l.repsPerDay),
      NeonCard(
        child: inRange.isEmpty
            ? StateMessage(text: l.noSessionsInRange, icon: Icons.insights)
            : RepChart(days: dayList, values: perDay),
      ),
      title(l.recentActivity),
      if (recent.isEmpty)
        StateMessage(text: l.noActivity, icon: Icons.history)
      else
        for (final lg in recent)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: NeonCard(
              child: Row(children: [
                Icon(LucideIcons.activity, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(names[lg.exerciseId] ?? l.exerciseFallback(lg.exerciseId),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: f.text, fontWeight: FontWeight.w700)),
                    Text(
                        lg.durationSec > 0
                            ? l.activitySummaryMinutes(lg.reps, lg.sets, (lg.durationSec / 60).ceil())
                            : l.activitySummary(lg.reps, lg.sets),
                        style: TextStyle(color: f.muted, fontSize: 12)),
                  ]),
                ),
                if (lg.completedAt != null)
                  Text('${lg.completedAt!.day}/${lg.completedAt!.month}',
                      style: TextStyle(color: f.muted, fontSize: 12)),
              ]),
            ),
          ),
      if (surface.hasRoot) ...[
        title(l.coachSuggestions),
        A2uiView(
          surface: surface,
          onEvent: (name, _) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.actionEvent(name)))),
        ),
      ],
    ]);
  }
}

/// Chọn giao diện: hệ thống / sáng / tối.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: themeMode,
        builder: (_, mode, _) => PopupMenuButton<ThemeMode>(
          tooltip: context.l10n.themeTooltip,
          icon: Icon(switch (mode) {
            ThemeMode.light => LucideIcons.sun,
            ThemeMode.dark => LucideIcons.moon,
            ThemeMode.system => LucideIcons.sunMoon,
          }),
          initialValue: mode,
          onSelected: setThemeMode,
          itemBuilder: (_) => [
            PopupMenuItem(value: ThemeMode.system, child: Text(context.l10n.themeSystem)),
            PopupMenuItem(value: ThemeMode.light, child: Text(context.l10n.themeLight)),
            PopupMenuItem(value: ThemeMode.dark, child: Text(context.l10n.themeDark)),
          ],
        ),
      );
}

/// Chọn ngôn ngữ: hệ thống / Tiếng Việt / English.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale?>(
        valueListenable: localeMode,
        builder: (_, loc, _) => PopupMenuButton<String>(
          tooltip: context.l10n.languageTooltip,
          icon: const Icon(LucideIcons.languages),
          initialValue: loc?.languageCode ?? 'system', // PopupMenu bỏ qua value null nên dùng chuỗi
          onSelected: (v) => setLocaleMode(v == 'system' ? null : Locale(v)),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'system', child: Text(context.l10n.languageSystem)),
            PopupMenuItem(value: 'vi', child: Text(context.l10n.languageVi)),
            PopupMenuItem(value: 'en', child: Text(context.l10n.languageEn)),
          ],
        ),
      );
}
