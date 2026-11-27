import 'package:calendar_agenda/calendar_agenda.dart';
import 'package:material_ui/material_ui.dart';

import 'package:intl/date_symbol_data_local.dart';

import '../../../core/locale_mode.dart';
import '../../../features/notifications/reminders.dart';
import '../../../features/schedule/schedule_repository.dart';
import '../../common/colo_extension.dart';
import 'add_schedule_view.dart';

/// Đặt/hủy thông báo nhắc của một lịch tập theo remind/done hiện tại.
Future<void> syncWorkoutReminder(BuildContext context, ScheduleItem it) {
  final id = Reminders.idFor(it.id, 0);
  if (!it.remind || it.done) return Reminders.cancel([id]);
  final l = context.l10n;
  return Reminders.once(id, l.kitActWorkoutReminder, '${it.exerciseName} | ${l.schedSetsReps(it.sets, it.reps)}', it.at);
}

class WorkoutScheduleView extends StatefulWidget {
  const WorkoutScheduleView({super.key});

  @override
  State<WorkoutScheduleView> createState() => _WorkoutScheduleViewState();
}

class _WorkoutScheduleViewState extends State<WorkoutScheduleView> {
  final CalendarAgendaController _calendarAgendaControllerAppBar =
      CalendarAgendaController();
  final _repo = ScheduleRepository();
  late DateTime _selectedDateAppBBar;
  List<ScheduleItem> _all = [];
  bool _fmtReady = false; // dữ liệu định dạng ngày của locale đã nạp

  List<ScheduleItem> get _dayItems =>
      [for (final i in _all) if (sameDay(i.at, _selectedDateAppBBar)) i]..sort((a, b) => a.at.compareTo(b.at));

  @override
  void initState() {
    super.initState();
    _selectedDateAppBBar = DateTime.now();
    initializeDateFormatting(appLang).whenComplete(() {
      if (mounted) setState(() => _fmtReady = true);
    });
    _reload();
  }

  Future<void> _reload() async {
    final all = await _repo.all();
    if (mounted) setState(() => _all = all);
  }

  Future<void> _confirmDelete(ScheduleItem it) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.schedDeleteTitle),
        content: Text(it.exerciseName),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.schedCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.schedDelete)),
        ],
      ),
    );
    if (ok == true) {
      await _repo.remove(it.id);
      await Reminders.cancel([Reminders.idFor(it.id, 0)]);
      await _reload();
    }
  }

  Future<void> _update(ScheduleItem it) async {
    await _repo.update(it);
    if (mounted) await syncWorkoutReminder(context, it);
    await _reload();
  }

  Future<void> _edit(ScheduleItem it) async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => AddScheduleView(date: it.at, item: it)));
    await _reload();
  }

  /// Mũi tên lịch: lùi/tiến một tuần, giữ trong khoảng ngày lịch hiển thị.
  void _shiftWeek(int dir) {
    final now = DateTime.now();
    var d = _selectedDateAppBBar.add(Duration(days: 7 * dir));
    final first = now.subtract(const Duration(days: 140)), last = now.add(const Duration(days: 60));
    if (d.isBefore(first)) d = first;
    if (d.isAfter(last)) d = last;
    _calendarAgendaControllerAppBar.goToDay(d);
  }

  String _diffLabel(String d) {
    final l = context.l10n;
    return switch (d) { 'medium' => l.schedDiffMedium, 'hard' => l.schedDiffHard, _ => l.schedDiffEasy };
  }

  Widget _item(ScheduleItem it) {
    final l = context.l10n;
    final t = '${it.at.hour.toString().padLeft(2, '0')}:${it.at.minute.toString().padLeft(2, '0')}';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: ListTile(
        onTap: () => _update(it.copyWith(done: !it.done)),
        onLongPress: () => _confirmDelete(it),
        leading: Icon(it.done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: it.done ? TColor.primaryColor2 : TColor.gray),
        title: Text(it.exerciseName,
            style: TextStyle(decoration: it.done ? TextDecoration.lineThrough : null, fontWeight: FontWeight.w600)),
        subtitle: Text('$t | ${l.schedSetsReps(it.sets, it.reps)} | ${_diffLabel(it.difficulty)}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            tooltip: l.kitActRemind,
            icon: Icon(it.remind ? Icons.notifications_active : Icons.notifications_none,
                color: it.remind ? TColor.primaryColor1 : TColor.gray),
            onPressed: () => _update(it.copyWith(remind: !it.remind)),
          ),
          IconButton(
            tooltip: l.kitActEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(it),
          ),
          IconButton(
            tooltip: l.schedDelete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(it),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              "assets/kit/img/black_btn.png",
              width: 15,
              height: 15,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          context.l10n.kitWorkScheduleTitle,
          style: TextStyle(
            color: TColor.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      backgroundColor: TColor.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_fmtReady)
          CalendarAgenda(
            // events chỉ được đọc lúc khởi tạo: đổi khóa để dựng lại khi số lịch/ngôn ngữ đổi
            key: ValueKey('$appLang-${_all.length}'),
            events: [for (final i in _all) i.at],
            controller: _calendarAgendaControllerAppBar,
            appbar: false,
            selectedDayPosition: SelectedDayPosition.center,
            leading: IconButton(
              onPressed: () => _shiftWeek(-1),
              icon: Image.asset(
                "assets/kit/img/ArrowLeft.png",
                width: 15,
                height: 15,
              ),
            ),
            training: IconButton(
              onPressed: () => _shiftWeek(1),
              icon: Image.asset(
                "assets/kit/img/ArrowRight.png",
                width: 15,
                height: 15,
              ),
            ),
            weekDay: WeekDay.short,
            dayNameFontSize: 12,
            dayNumberFontSize: 16,
            dayBGColor: Colors.grey.withValues(alpha: 0.15),
            titleSpaceBetween: 15,
            backgroundColor: Colors.transparent,
            // fullCalendar: false,
            fullCalendarScroll: FullCalendarScroll.horizontal,
            fullCalendarDay: WeekDay.short,
            selectedDateColor: Colors.white,
            dateColor: TColor.black,
            locale: appLang,

            initialDate: _selectedDateAppBBar,
            calendarEventColor: TColor.primaryColor2,
            firstDate: DateTime.now().subtract(const Duration(days: 140)),
            lastDate: DateTime.now().add(const Duration(days: 60)),

            onDateSelected: (date) {
              setState(() => _selectedDateAppBBar = date);
            },
            selectedDayLogo: Container(
              width: double.maxFinite,
              height: double.maxFinite,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: TColor.primaryG,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
          ),
          Expanded(
            child: _dayItems.isEmpty
                ? Center(child: Text(context.l10n.schedEmptyDay, style: TextStyle(color: TColor.gray)))
                : ListView(children: [for (final it in _dayItems) _item(it)]),
          ),
        ],
      ),
      floatingActionButton: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddScheduleView(date: _selectedDateAppBBar),
            ),
          );
          _reload();
        },
        child: Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: TColor.secondaryG),
            borderRadius: BorderRadius.circular(27.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(Icons.add, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}
