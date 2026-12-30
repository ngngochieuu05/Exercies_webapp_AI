import '../common/app_popup.dart';
import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/controllers/sleep_controller.dart';
import 'package:exercies_app_vlm/models/activity_store.dart' show SleepAlarm;
import 'package:material_ui/material_ui.dart';

import '../common/colo_extension.dart';
import '../widgets/icon_title_next_row.dart';
import '../widgets/round_button.dart';
import 'sleep_schedule_view.dart';

class SleepAddAlarmView extends StatefulWidget {
  final SleepController controller;
  final DateTime date;

  /// Có giá trị: sửa lịch này thay vì thêm mới.
  final SleepAlarm? alarm;
  const SleepAddAlarmView({super.key, required this.controller, required this.date, this.alarm});

  @override
  State<SleepAddAlarmView> createState() => _SleepAddAlarmViewState();
}

class _SleepAddAlarmViewState extends State<SleepAddAlarmView> {
  late SleepAlarm _a = widget.alarm ?? SleepAlarm(id: DateTime.now().microsecondsSinceEpoch.toString());

  bool get positive => _a.vibrate;

  String get _repeatLabel {
    final l = context.l10n;
    final d = [..._a.days]..sort();
    if (d.isEmpty) return l.kitActOnce;
    if (d.length == 7) return l.kitActEveryDay;
    if (d.join() == '12345') return l.kitSleepMonToFri;
    return d.map((x) => weekdayShort(l, x)).join(', ');
  }

  Future<void> _pickBedtime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: _a.bedHour, minute: _a.bedMinute));
    if (t != null) setState(() => _a = _a.copyWith(bedHour: t.hour, bedMinute: t.minute));
  }

  Future<void> _pickDuration() async {
    final l = context.l10n;
    final v = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: TColor.white,
      builder: (ctx) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (var m = 240; m <= 720; m += 30)
            ListTile(
              title: Text(l.kitSleepHm(m ~/ 60, m % 60)),
              selected: m == _a.sleepMinutes,
              onTap: () => Navigator.pop(ctx, m),
            ),
        ]),
      ),
    );
    if (v != null) setState(() => _a = _a.copyWith(sleepMinutes: v));
  }

  Future<void> _pickDays() async {
    final l = context.l10n;
    final sel = {..._a.days};
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(l.kitSleepRepeat),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var d = 1; d <= 7; d++)
              CheckboxListTile(
                dense: true,
                title: Text(weekdayShort(l, d)),
                value: sel.contains(d),
                onChanged: (v) => setS(() => v == true ? sel.add(d) : sel.remove(d)),
              ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.schedCancel)),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.kitActOk)),
          ],
        ),
      ),
    );
    if (ok == true) setState(() => _a = _a.copyWith(days: sel.toList()..sort()));
  }

  Future<void> _save() async {
    final a = _a.copyWith(enabled: true, onceDate: widget.date);
    final ok = await widget.controller.saveAlarm(a, context.l10n);
    if (!mounted) return;
    if (ok) {
      AppPopup.show(context, context.l10n.schedSaved);
      Navigator.pop(context, true);
    } else {
      AppPopup.show(context, "Không lưu được lịch ngủ. Kiểm tra kết nối rồi thử lại.");
    }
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
              "assets/kit/img/closed_btn.png",
              width: 15,
              height: 15,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          widget.alarm == null ? context.l10n.kitSleepAddAlarm : context.l10n.kitActEditAlarm,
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
            const SizedBox(height: 8),
            IconTitleNextRow(
              icon: "assets/kit/img/Bed_Add.png",
              title: context.l10n.kitSleepBedtime,
              time: hhmm(_a.bedHour, _a.bedMinute),
              color: TColor.lightGray,
              onPressed: _pickBedtime,
            ),
            const SizedBox(height: 10),
            IconTitleNextRow(
              icon: "assets/kit/img/HoursTime.png",
              title: context.l10n.kitSleepHoursOfSleep,
              time: context.l10n.kitSleepHm(_a.sleepMinutes ~/ 60, _a.sleepMinutes % 60),
              color: TColor.lightGray,
              onPressed: _pickDuration,
            ),
            const SizedBox(height: 10),
            IconTitleNextRow(
              icon: "assets/kit/img/Repeat.png",
              title: context.l10n.kitSleepRepeat,
              time: _repeatLabel,
              color: TColor.lightGray,
              onPressed: _pickDays,
            ),
            const SizedBox(height: 10),
            IconTitleNextRow(
              icon: "assets/kit/img/alaarm.png",
              title: context.l10n.kitSleepAlarm,
              time: hhmm(_a.wakeHour, _a.wakeMinute),
              color: TColor.lightGray,
              onPressed: _pickDuration,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: TColor.lightGray,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 15),
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    child: Image.asset(
                      "assets/kit/img/Vibrate.png",
                      width: 18,
                      height: 18,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.kitSleepVibrate,
                      style: TextStyle(color: TColor.gray, fontSize: 12),
                    ),
                  ),

                  SizedBox(
                    height: 30,
                    child: Transform.scale(
                      scale: 0.7,
                      child: CustomAnimatedToggleSwitch<bool>(
                        current: positive,
                        values: [false, true],
                        dif: 0.0,
                        indicatorSize: const Size.square(30.0),
                        animationDuration: const Duration(milliseconds: 200),
                        animationCurve: Curves.linear,
                        onChanged: (b) => setState(() => _a = _a.copyWith(vibrate: b)),
                        iconBuilder: (context, local, global) {
                          return const SizedBox();
                        },
                        defaultCursor: SystemMouseCursors.click,
                        onTap: () => setState(() => _a = _a.copyWith(vibrate: !positive)),
                        iconsTappable: false,
                        wrapperBuilder: (context, global, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                left: 10.0,
                                right: 10.0,
                                height: 30.0,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: TColor.secondaryG,
                                    ),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(50.0),
                                    ),
                                  ),
                                ),
                              ),
                              child,
                            ],
                          );
                        },
                        foregroundIndicatorBuilder: (context, global) {
                          return SizedBox.fromSize(
                            size: const Size(10, 10),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: TColor.white,
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(50.0),
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    spreadRadius: 0.05,
                                    blurRadius: 1.1,
                                    offset: Offset(0.0, 0.8),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            RoundButton(title: widget.alarm == null ? context.l10n.kitSleepAdd : context.l10n.kitWorkSave, onPressed: _save),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
