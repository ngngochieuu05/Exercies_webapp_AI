import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../ui/ui.dart';
import 'add_schedule_screen.dart';
import 'schedule_repository.dart';

const _wd = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, this.repository});
  final ScheduleRepository? repository;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late final repo = widget.repository ?? ScheduleRepository();
  final today = DateTime.now();
  late DateTime selected = today;
  // Dải 4 tuần: bắt đầu từ thứ Hai của tuần trước.
  late final DateTime start = DateTime(today.year, today.month, today.day - (today.weekday - 1) - 7);
  final scroll = ScrollController(initialScrollOffset: 7 * 60.0);
  List<ScheduleItem> items = [];
  Set<int> marked = {}; // chỉ số ngày trong dải có lịch

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final all = await repo.all();
    if (!mounted) return;
    setState(() {
      items = [for (final i in all) if (sameDay(i.at, selected)) i]..sort((a, b) => a.at.compareTo(b.at));
      marked = {for (final i in all) DateTime(i.at.year, i.at.month, i.at.day).difference(start).inDays};
    });
  }

  Future<void> _add() async {
    final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
            builder: (_) => AddScheduleScreen(initialDay: selected, repository: repo)));
    if (ok == true) _load();
  }

  Widget _day(int i) {
    final d = start.add(Duration(days: i));
    final sel = sameDay(d, selected);
    final f = context.fit;
    return GestureDetector(
      onTap: () {
        selected = d;
        _load();
      },
      child: Container(
        width: 52,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: sel ? electricLime : f.cardAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: sel ? electricLime : f.border),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(_wd[d.weekday - 1], style: TextStyle(fontSize: 12, color: sel ? f.onGradient : f.muted)),
          const SizedBox(height: 4),
          Text('${d.day}',
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 18, color: sel ? f.onGradient : f.text)),
          const SizedBox(height: 4),
          Icon(Icons.circle,
              size: 6,
              color: marked.contains(i) ? (sel ? f.onGradient : electricCyan) : Colors.transparent),
        ]),
      ),
    );
  }

  Widget _item(ScheduleItem it) {
    final f = context.fit;
    final time = '${it.at.hour.toString().padLeft(2, '0')}:${it.at.minute.toString().padLeft(2, '0')}';
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(width: 48, child: Text(time, style: TextStyle(color: f.muted, fontWeight: FontWeight.w600))),
        Column(children: [
          Icon(it.done ? Icons.check_circle : Icons.circle_outlined,
              size: 18, color: it.done ? electricLime : f.muted),
          Expanded(child: Container(width: 2, color: f.border)),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NeonCard(
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(it.exerciseName,
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            decoration: it.done ? TextDecoration.lineThrough : null)),
                    Text('${it.sets} hiệp x ${it.reps} lần',
                        style: TextStyle(color: f.muted, fontSize: 13)),
                  ]),
                ),
                IconButton(
                  tooltip: it.done ? 'Bỏ hoàn thành' : 'Đánh dấu hoàn thành',
                  icon: Icon(it.done ? Icons.undo : Icons.check),
                  onPressed: () async {
                    await repo.toggleDone(it.id);
                    _load();
                  },
                ),
                IconButton(
                  tooltip: 'Xóa',
                  icon: Icon(Icons.delete_outline, color: f.danger),
                  onPressed: () async {
                    await repo.remove(it.id);
                    _load();
                  },
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton(
            tooltip: 'Thêm lịch tập', onPressed: _add, child: const Icon(Icons.add)),
        body: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: ScreenHeader('Lịch Tập', subtitle: 'Lên lịch và theo dõi buổi tập của bạn'),
            ),
            SizedBox(
              height: 84,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                controller: scroll,
                itemCount: 28,
                itemBuilder: (_, i) => _day(i),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: items.isEmpty
                  ? const StateMessage(
                      text: 'Chưa có buổi tập nào trong ngày này.', icon: Icons.event_available)
                  : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 80), children: [
                      for (final it in items) _item(it),
                    ]),
            ),
          ]),
        ),
      );
}
