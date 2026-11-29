import 'package:calendar_agenda/calendar_agenda.dart';
import 'package:exercies_app_vlm/kit/view/sleep_tracker/sleep_add_alarm_view.dart';

import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/data/activity_store.dart';
import 'package:exercies_app_vlm/features/notifications/reminders.dart';
import 'package:exercies_app_vlm/l10n/app_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_animation_progress_bar/simple_animation_progress_bar.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/round_button.dart';
import '../../common_widget/today_sleep_schedule_row.dart';

/// Thời gian ngủ khuyến nghị (8h30) để tính % đêm nay.
const idealSleepMinutes = 510;

String weekdayShort(AppLocalizations l, int d) =>
    [l.kitSleepMon, l.kitSleepTue, l.kitSleepWed, l.kitSleepThu, l.kitSleepFri, l.kitSleepSat, l.kitSleepSun][d - 1];

String hhmm(int h, int m) => '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

/// Hủy rồi đặt lại thông báo giờ ngủ/báo thức của [a] (tắt thì chỉ hủy).
Future<void> syncSleepReminders(BuildContext context, SleepAlarm a) async {
  final l = context.l10n;
  final base = Reminders.idFor(a.id, 1);
  await Reminders.cancel([for (var i = 0; i < 16; i++) base + i]);
  if (!a.enabled || SleepStore.remote) return;
  final now = DateTime.now();
  final bedBody = l.kitActBedtimeBody(hhmm(a.wakeHour, a.wakeMinute));
  if (a.days.isEmpty) {
    await Reminders.once(base, l.kitSleepBedtime, bedBody, a.nextBedtime(now), vibrate: a.vibrate);
    await Reminders.once(base + 1, l.kitSleepAlarm, l.kitActWakeBody, a.nextWake(now), vibrate: a.vibrate);
    return;
  }
  for (final d in a.days) {
    final bed = SleepAlarm(id: a.id, bedHour: a.bedHour, bedMinute: a.bedMinute, days: [d]).nextBedtime(now);
    await Reminders.weekly(base + d * 2, l.kitSleepBedtime, bedBody, bed, vibrate: a.vibrate);
    await Reminders.weekly(base + d * 2 + 1, l.kitSleepAlarm, l.kitActWakeBody,
        bed.add(Duration(minutes: a.sleepMinutes)), vibrate: a.vibrate);
  }
}

Future<void> _setEnabled(BuildContext context, SleepAlarm a, bool on) async {
  final n = a.copyWith(enabled: on);
  try {
    await SleepStore.saveAlarm(n);
    if (context.mounted) await syncSleepReminders(context, n);
  } catch (_) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không cập nhật được lịch ngủ. Vui lòng thử lại.')));
  }
}

Future<void> _delete(BuildContext context, SleepAlarm a) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.kitActDeleteAlarm),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.schedCancel)),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.schedDelete)),
      ],
    ),
  );
  if (ok != true) return;
  try {
    await SleepStore.removeAlarm(a.id);
    if (context.mounted) await syncSleepReminders(context, a.copyWith(enabled: false));
  } catch (_) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không xóa được lịch ngủ. Vui lòng thử lại.')));
  }
}

/// Hai dòng (giờ ngủ, báo thức) cho mỗi lịch áp dụng vào [day]; "sau ..." tính từ bây giờ.
List<Widget> sleepRows(BuildContext context, List<SleepAlarm> alarms, DateTime day) {
  final l = context.l10n;
  final now = DateTime.now();
  String inDur(DateTime t) {
    final m = t.difference(now).inMinutes;
    return l.kitSleepInDuration(m ~/ 60, m % 60);
  }

  final list = [for (final a in alarms) if (a.appliesOn(day)) a]
    ..sort((a, b) => (a.bedHour * 60 + a.bedMinute).compareTo(b.bedHour * 60 + b.bedMinute));
  return [
    for (final a in list) ...[
      for (final bed in [true, false])
        TodaySleepScheduleRow(
          sObj: {
            "name": bed ? l.kitSleepBedtime : l.kitSleepAlarm,
            "image": bed ? "assets/kit/img/bed.png" : "assets/kit/img/alaarm.png",
            "time": bed ? hhmm(a.bedHour, a.bedMinute) : hhmm(a.wakeHour, a.wakeMinute),
            "duration": a.enabled ? inDur(bed ? a.nextBedtime(now) : a.nextWake(now)) : l.kitActOff,
          },
          value: a.enabled,
          onChanged: (on) => _setEnabled(context, a, on),
          onEdit: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => SleepAddAlarmView(date: day, alarm: a))),
          onDelete: () => _delete(context, a),
        ),
    ],
  ];
}

class SleepScheduleView extends StatefulWidget {
  const SleepScheduleView({super.key});

  @override
  State<SleepScheduleView> createState() => _SleepScheduleViewState();
}

class _SleepScheduleViewState extends State<SleepScheduleView> {
  final CalendarAgendaController _calendarAgendaControllerAppBar =
      CalendarAgendaController();
  late DateTime _selectedDateAppBBar;
  bool _fmtReady = false; // dữ liệu định dạng ngày của locale đã nạp

  @override
  void initState() {
    super.initState();
    _selectedDateAppBBar = DateTime.now();
    initializeDateFormatting(appLang).whenComplete(() {
      if (mounted) setState(() => _fmtReady = true);
    });
    SleepStore.load();
  }

  /// Mũi tên lịch: lùi/tiến một tuần trong khoảng ngày hiển thị.
  void _shiftWeek(int dir) {
    final now = DateTime.now();
    var d = _selectedDateAppBBar.add(Duration(days: 7 * dir));
    final first = now.subtract(const Duration(days: 140)), last = now.add(const Duration(days: 60));
    if (d.isBefore(first)) d = first;
    if (d.isAfter(last)) d = last;
    _calendarAgendaControllerAppBar.goToDay(d);
  }

  void _learnMore() {
    final l = context.l10n;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.kitSleepIdeal),
        content: Text(l.kitActSleepTips),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.kitActClose))],
      ),
    );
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
          context.l10n.kitSleepScheduleTitle,
          style: TextStyle(
              color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      backgroundColor: TColor.white,
      body: ValueListenableBuilder<List<SleepAlarm>>(
        valueListenable: SleepStore.alarms,
        builder: (context, alarms, _) {
          final rows = sleepRows(context, alarms, _selectedDateAppBBar);
          final tonight = ([for (final a in alarms) if (a.enabled && a.appliesOn(_selectedDateAppBBar)) a]
                ..sort((a, b) => (a.bedHour * 60 + a.bedMinute).compareTo(b.bedHour * 60 + b.bedMinute)))
              .firstOrNull;
          return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  child: Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(20),
                    height: media.width * 0.4,
                    decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          TColor.primaryColor2.withOpacity(0.4),
                          TColor.primaryColor1.withOpacity(0.4)
                        ]),
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(
                                height: 15,
                              ),
                              Text(
                                context.l10n.kitSleepIdeal,
                                style: TextStyle(
                                  color: TColor.black,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                context.l10n.kitSleepHm(idealSleepMinutes ~/ 60, idealSleepMinutes % 60),
                                style: TextStyle(
                                    color: TColor.primaryColor2,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500),
                              ),
                              const Spacer(),
                              SizedBox(
                                width: 110,
                                height: 35,
                                child: RoundButton(
                                    title: context.l10n.kitSleepLearnMore,
                                    fontSize: 12,
                                    onPressed: _learnMore),
                              )
                            ]),
                        Image.asset(
                          "assets/kit/img/sleep_schedule.png",
                          width: media.width * 0.35,
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: media.width * 0.05,
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  child: Text(
                    context.l10n.kitSleepYourSchedule,
                    style: TextStyle(
                        color: TColor.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                if (_fmtReady)
                CalendarAgenda(
                  key: ValueKey(appLang),
                  controller: _calendarAgendaControllerAppBar,
                  appbar: false,
                  selectedDayPosition: SelectedDayPosition.center,
                  leading: IconButton(
                      onPressed: () => _shiftWeek(-1),
                      icon: Image.asset(
                        "assets/kit/img/ArrowLeft.png",
                        width: 15,
                        height: 15,
                      )),
                  training: IconButton(
                      onPressed: () => _shiftWeek(1),
                      icon: Image.asset(
                        "assets/kit/img/ArrowRight.png",
                        width: 15,
                        height: 15,
                      )),
                  weekDay: WeekDay.short,
                  dayNameFontSize: 12,
                  dayNumberFontSize: 16,
                  dayBGColor: Colors.grey.withOpacity(0.15),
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
                          end: Alignment.bottomCenter),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
                SizedBox(
                  height: media.width * 0.03,
                ),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Text(context.l10n.kitActNoAlarm, style: TextStyle(color: TColor.gray, fontSize: 12)),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(children: rows),
                ),
                if (tonight != null)
                Container(
                    width: double.maxFinite,
                    margin: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          TColor.secondaryColor2.withOpacity(0.4),
                          TColor.secondaryColor1.withOpacity(0.4)
                        ]),
                        borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.kitSleepTonight(tonight.sleepMinutes ~/ 60, tonight.sleepMinutes % 60),
                          style: TextStyle(
                            color: TColor.black,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SimpleAnimationProgressBar(
                              height: 15,
                              width: media.width - 80,
                              backgroundColor: Colors.grey.shade100,
                              foregroundColor: Colors.purple,
                              ratio: (tonight.sleepMinutes / idealSleepMinutes).clamp(0.0, 1.0),
                              direction: Axis.horizontal,
                              curve: Curves.fastLinearToSlowEaseIn,
                              duration: const Duration(seconds: 3),
                              borderRadius: BorderRadius.circular(7.5),
                              gradientColor: LinearGradient(
                                  colors: TColor.secondaryG,
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight),
                            ),
                            Text(
                              "${(tonight.sleepMinutes * 100 / idealSleepMinutes).clamp(0, 100).round()}%",
                              style: TextStyle(
                                color: TColor.black,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )),
              ],
            ),
            SizedBox(
              height: media.width * 0.05,
            ),
          ],
        ),
      );
        },
      ),
      floatingActionButton: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SleepAddAlarmView(
                date: _selectedDateAppBBar,
              ),
            ),
          );
        },
        child: Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
              gradient: LinearGradient(colors: TColor.secondaryG),
              borderRadius: BorderRadius.circular(27.5),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))
              ]),
          alignment: Alignment.center,
          child: Icon(
            Icons.add,
            size: 20,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
