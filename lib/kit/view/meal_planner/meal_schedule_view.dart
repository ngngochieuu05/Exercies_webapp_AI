import 'package:calendar_agenda/calendar_agenda.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/data/activity_store.dart';
import 'package:exercies_app_vlm/features/notifications/reminders.dart';
import 'package:exercies_app_vlm/l10n/app_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/meal_food_schedule_row.dart';
import '../../common_widget/nutritions_row.dart';
import 'meal_food_details_view.dart';

String slotLabel(AppLocalizations l, String slot) => switch (slot) {
      'lunch' => l.kitMealLunch,
      'snack' => l.kitMealSnacks,
      'dinner' => l.kitMealDinner,
      _ => l.kitMealBreakfast,
    };

String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Mở danh sách món để thêm vào bữa [slot] của ngày [date].
Future<void> openAddFood(BuildContext context, String slot, DateTime date) => Navigator.push(
    context,
    MaterialPageRoute(
        builder: (_) => MealFoodDetailsView(eObj: {"name": slotLabel(context.l10n, slot), "slot": slot, "date": date})));

/// Bật nhắc: chọn giờ rồi đặt thông báo một lần; đang bật thì tắt.
Future<void> toggleMealReminder(BuildContext context, MealEntry e) async {
  final l = context.l10n;
  final id = Reminders.idFor(e.id, 2);
  final messenger = ScaffoldMessenger.of(context);
  if (e.remind) {
    try { await MealStore.save(e.copyWith(remind: false)); } catch (_) { messenger.showSnackBar(const SnackBar(content: Text("Không lưu được / Save failed"))); return; }
    await Reminders.cancel([id]);
    messenger.showSnackBar(SnackBar(content: Text(l.kitActReminderOff)));
    return;
  }
  final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(e.at));
  if (t == null) return;
  final n = e.copyWith(at: DateTime(e.at.year, e.at.month, e.at.day, t.hour, t.minute), remind: true);
  try { await MealStore.save(n); } catch (_) { messenger.showSnackBar(const SnackBar(content: Text("Không lưu được / Save failed"))); return; }
  await Reminders.once(id, l.kitActMealReminder, '${slotLabel(l, n.slot)}: ${n.name}', n.at);
  messenger.showSnackBar(SnackBar(content: Text(l.kitActReminderSet(_hhmm(n.at)))));
}

Future<bool> deleteMeal(BuildContext context, MealEntry e) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await MealStore.remove(e.id);
    await Reminders.cancel([Reminders.idFor(e.id, 2)]);
    return true;
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text('Không xóa được / Delete failed')));
    return false;
  }
}

class MealScheduleView extends StatefulWidget {
  const MealScheduleView({super.key});

  @override
  State<MealScheduleView> createState() => _MealScheduleViewState();
}

class _MealScheduleViewState extends State<MealScheduleView> {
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
    MealStore.load();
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

  List<Widget> _section(List<MealEntry> all, String slot) {
    final l = context.l10n;
    final items = MealStore.forDay(all, _selectedDateAppBBar, slot: slot);
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              slotLabel(l, slot),
              style: TextStyle(
                color: TColor.black,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: () => openAddFood(context, slot, _selectedDateAppBBar),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(
                  l.kitMealItemsCalories(items.length, MealTotals.of(items).kcal),
                  style: TextStyle(color: TColor.gray, fontSize: 12),
                ),
                const SizedBox(width: 4),
                Icon(Icons.add_circle_outline, size: 18, color: TColor.primaryColor1),
              ]),
            ),
          ],
        ),
      ),
      ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: items.length,
        itemBuilder: (context, index) {
          final e = items[index];
          return MealFoodScheduleRow(
            mObj: {"name": e.name, "image": e.image, "time": "${_hhmm(e.at)} | ${e.kcal} kCal"},
            index: index,
            onRemind: () => toggleMealReminder(context, e),
            onDelete: () => deleteMeal(context, e),
          );
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l = context.l10n;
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
          l.kitMealScheduleTitle,
          style: TextStyle(
            color: TColor.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      backgroundColor: TColor.white,
      body: ValueListenableBuilder<List<MealEntry>>(
        valueListenable: MealStore.meals,
        builder: (context, all, _) {
          final t = MealTotals.of(MealStore.forDay(all, _selectedDateAppBBar)), g = MealStore.target;
          final nutritionArr = [
            {"title": l.kitMealCalories, "image": "assets/kit/img/burn.png", "unit_name": "kCal", "value": t.kcal, "max_value": g.kcal},
            {"title": l.kitMealProteins, "image": "assets/kit/img/proteins.png", "unit_name": "g", "value": t.protein, "max_value": g.protein},
            {"title": l.kitMealFats, "image": "assets/kit/img/egg.png", "unit_name": "g", "value": t.fat, "max_value": g.fat},
            {"title": l.kitMealCarbo, "image": "assets/kit/img/carbo.png", "unit_name": "g", "value": t.carbs, "max_value": g.carbs},
          ];
          return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_fmtReady)
          CalendarAgenda(
            // events chỉ được đọc lúc khởi tạo: đổi khóa để dựng lại khi số món/ngôn ngữ đổi
            key: ValueKey('$appLang-${all.length}'),
            events: [for (final e in all) e.at],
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
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in mealSlots) ..._section(all, s),
                  SizedBox(height: media.width * 0.05),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l.kitMealTodayNutritions,
                          style: TextStyle(
                            color: TColor.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: nutritionArr.length,
                    itemBuilder: (context, index) => NutritionRow(nObj: nutritionArr[index]),
                  ),
                  SizedBox(height: media.width * 0.05),
                ],
              ),
            ),
          ),
        ],
      );
        },
      ),
    );
  }
}
