import 'package:material_ui/material_ui.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/a2ui/a2ui.dart';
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
    load();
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
      error = 'Không thể tải dữ liệu tập luyện: $e';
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
      body = StateMessage(text: error!, icon: Icons.cloud_off, isError: true, onRetry: load, retryLabel: 'Thử lại');
    } else {
      body = _content(context);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Thể trạng & Thống kê'), actions: [
          const ThemeModeButton(),
        ]),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(padding: const EdgeInsets.all(16), children: [body]),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final f = context.fit;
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
        NeonChip(label: '7 ngày', selected: days == 7, onTap: () => setState(() => days = 7)),
        const SizedBox(width: 8),
        NeonChip(label: '30 ngày', selected: days == 30, onTap: () => setState(() => days = 30)),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: StatTile(icon: LucideIcons.dumbbell, value: '${inRange.length}', label: 'Buổi tập')),
        const SizedBox(width: 8),
        Expanded(child: StatTile(icon: LucideIcons.flame, value: '${perDay.fold(0, (a, b) => a + b)}', label: 'Rep')),
        const SizedBox(width: 8),
        Expanded(child: StatTile(icon: LucideIcons.timer, value: '$minutes', label: 'Phút')),
      ]),
      title('Số rep theo ngày'),
      NeonCard(
        child: inRange.isEmpty
            ? const StateMessage(text: 'Chưa có buổi tập nào trong khoảng này', icon: Icons.insights)
            : RepChart(days: dayList, values: perDay),
      ),
      title('Hoạt động gần đây'),
      if (recent.isEmpty)
        const StateMessage(text: 'Chưa có hoạt động. Hoàn thành một bài tập để xem tại đây.', icon: Icons.history)
      else
        for (final l in recent)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: NeonCard(
              child: Row(children: [
                Icon(LucideIcons.activity, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(names[l.exerciseId] ?? 'Bài tập ${l.exerciseId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: f.text, fontWeight: FontWeight.w700)),
                    Text(
                        '${l.reps} rep x ${l.sets} set${l.durationSec > 0 ? ' - ${(l.durationSec / 60).ceil()} phút' : ''}',
                        style: TextStyle(color: f.muted, fontSize: 12)),
                  ]),
                ),
                if (l.completedAt != null)
                  Text('${l.completedAt!.day}/${l.completedAt!.month}',
                      style: TextStyle(color: f.muted, fontSize: 12)),
              ]),
            ),
          ),
      if (surface.hasRoot) ...[
        title('Gợi ý từ huấn luyện viên'),
        A2uiView(
          surface: surface,
          onEvent: (name, _) =>
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hành động: $name'))),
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
          tooltip: 'Giao diện',
          icon: Icon(switch (mode) {
            ThemeMode.light => LucideIcons.sun,
            ThemeMode.dark => LucideIcons.moon,
            ThemeMode.system => LucideIcons.sunMoon,
          }),
          initialValue: mode,
          onSelected: setThemeMode,
          itemBuilder: (_) => const [
            PopupMenuItem(value: ThemeMode.system, child: Text('Theo hệ thống')),
            PopupMenuItem(value: ThemeMode.light, child: Text('Sáng')),
            PopupMenuItem(value: ThemeMode.dark, child: Text('Tối')),
          ],
        ),
      );
}
