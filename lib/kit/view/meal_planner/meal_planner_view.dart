import '../../common/app_popup.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:exercies_app_vlm/data/food_repository.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/data/activity_store.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../common/common.dart';
import '../../common_widget/find_eat_cell.dart';
import '../../common_widget/round_button.dart';
import '../../common_widget/today_meal_row.dart';
import 'meal_food_details_view.dart';
import 'meal_schedule_view.dart';

class MealPlannerView extends StatefulWidget {
  const MealPlannerView({super.key});

  @override
  State<MealPlannerView> createState() => _MealPlannerViewState();
}

class _MealPlannerViewState extends State<MealPlannerView> {
  int _days = 7; // biểu đồ: 7 (tuần) hoặc 30 (tháng) ngày gần nhất
  String? _slot; // lọc bữa hôm nay; null = tất cả
  final Set<String> _savingCompletion = {};
  final _today = dayOf(DateTime.now());

  @override
  void initState() {
    super.initState();
    MealStore.load();
    FoodRepository.load().then((_) { if (mounted) setState(() {}); }).catchError((Object _) {});
  }

  Future<void> _toggleCompletion(MealEntry meal) async {
    if (_savingCompletion.contains(meal.id)) return;
    setState(() { _savingCompletion.add(meal.id); });
    try {
      await MealStore.save(meal.copyWith(completed: !meal.completed));
    } catch (_) {
      if (mounted) {
        AppPopup.show(context, Localizations.localeOf(context).languageCode == 'vi'
            ? 'Không lưu được trạng thái bữa ăn. Hãy thử lại.'
            : 'Could not save meal status. Please retry.');
      }
    } finally {
      if (mounted) setState(() { _savingCompletion.remove(meal.id); });
    }
  }

  List get findEatArr => [
        for (final (i, s) in mealSlots.indexed)
          {
            "name": slotLabel(context.l10n, s),
            "slot": s,
            "image": "assets/kit/img/m_${i % 2 + 3}.png",
            "number": context.l10n.kitMealFoodsCount(foodCatalog(context).length),
          },
      ];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<MealEntry>>(
      valueListenable: MealStore.meals, builder: (context, _, _) => _build(context));

  Widget _build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final todayMeals = MealStore.forDay(MealStore.meals.value, _today, slot: _slot);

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
          context.l10n.kitMealPlannerTitle,
          style: TextStyle(
              color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      backgroundColor: TColor.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<String?>(valueListenable: MealStore.error,
              builder: (_, error, _) => error == null ? const SizedBox.shrink() : ListTile(
                title: Text(error), trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: MealStore.load))),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.kitMealNutritions,
                        style: TextStyle(
                            color: TColor.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w700),
                      ),
                      Container(
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: TColor.primaryG),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              items: [(7, context.l10n.kitMealWeekly), (30, context.l10n.kitMealMonthly)]
                                  .map((p) => DropdownMenuItem(
                                        value: p.$1,
                                        child: Text(
                                          p.$2,
                                          style: TextStyle(color: TColor.black, fontSize: 14),
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (v) => setState(() => _days = v ?? 7),
                              borderRadius: BorderRadius.circular(14),
                              icon:
                                  Icon(Icons.expand_more, color: Colors.white),
                              hint: Text(
                                _days == 7 ? context.l10n.kitMealWeekly : context.l10n.kitMealMonthly,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                            ),
                          )),
                    ],
                  ),
                  SizedBox(
                    height: media.width * 0.05,
                  ),
                  Container(
                      padding: const EdgeInsets.only(left: 15),
                      height: media.width * 0.5,
                      width: double.maxFinite,
                      child: LineChart(
                        LineChartData(
                          // showingTooltipIndicators:
                          //     showingTooltipOnSpots.map((index) {
                          //   return ShowingTooltipIndicators([
                          //     LineBarSpot(
                          //       tooltipsOnBar,
                          //       lineBarsData.indexOf(tooltipsOnBar),
                          //       tooltipsOnBar.spots[index],
                          //     ),
                          //   ]);
                          // }).toList(),
                          lineTouchData: LineTouchData(
                            enabled: true,
                            handleBuiltInTouches: false,
                            touchCallback: (FlTouchEvent event,
                                LineTouchResponse? response) {
                              // if (response == null || response.lineBarSpots == null) {
                              //   return;
                              // }
                              // if (event is FlTapUpEvent) {
                              //   final spotIndex =
                              //       response.lineBarSpots!.first.spotIndex;
                              //   showingTooltipOnSpots.clear();
                              //   setState(() {
                              //     showingTooltipOnSpots.add(spotIndex);
                              //   });
                              // }
                            },
                            mouseCursorResolver: (FlTouchEvent event,
                                LineTouchResponse? response) {
                              if (response == null ||
                                  response.lineBarSpots == null) {
                                return SystemMouseCursors.basic;
                              }
                              return SystemMouseCursors.click;
                            },
                            getTouchedSpotIndicator: (LineChartBarData barData,
                                List<int> spotIndexes) {
                              return spotIndexes.map((index) {
                                return TouchedSpotIndicatorData(
                                  FlLine(
                                    color: Colors.transparent,
                                  ),
                                  FlDotData(
                                    show: true,
                                    getDotPainter:
                                        (spot, percent, barData, index) =>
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
                              getTooltipItems:
                                  (List<LineBarSpot> lineBarsSpot) {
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
                          minX: 1,
                          maxX: _days.toDouble(),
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
                                color: TColor.gray.withOpacity(0.15),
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
                      )),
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
                          context.l10n.kitMealDailySchedule,
                          style: TextStyle(
                              color: TColor.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w700),
                        ),
                        SizedBox(
                          width: 70,
                          height: 25,
                          child: RoundButton(
                            title: context.l10n.kitMealCheck,
                            type: RoundButtonType.bgGradient,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            onPressed: () {
                               Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const MealScheduleView(),
                                ),
                              );
                            },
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
                        context.l10n.kitMealTodayMeals,
                        style: TextStyle(
                            color: TColor.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w700),
                      ),
                      Container(
                          height: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: TColor.primaryG),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              items: [null, ...mealSlots]
                                  .map((s) => DropdownMenuItem(
                                        value: s ?? '',
                                        child: Text(
                                          s == null ? context.l10n.kitActAll : slotLabel(context.l10n, s),
                                          style: TextStyle(color: TColor.black, fontSize: 14),
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (v) => setState(() => _slot = (v == null || v.isEmpty) ? null : v),
                              borderRadius: BorderRadius.circular(14),
                              icon:
                                  Icon(Icons.expand_more, color: Colors.white),
                              hint: Text(
                                _slot == null ? context.l10n.kitActAll : slotLabel(context.l10n, _slot!),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                            ),
                          )),
                    ],
                  ),
                  SizedBox(
                    height: media.width * 0.05,
                  ),
                  if (todayMeals.isEmpty)
                    Text(context.l10n.kitActNoMeals, style: TextStyle(color: TColor.gray, fontSize: 12)),
                  for (final e in todayMeals)
                    Dismissible(
                      key: ValueKey(e.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => deleteMeal(context, e),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: Icon(Icons.delete_outline, color: TColor.gray),
                      ),
                      child: TodayMealRow(
                        mObj: {"name": "${e.name} | ${e.kcal} kCal", "image": e.image, "food_id": e.foodId, "time": dateToString(e.at)},
                        remind: e.remind,
                        completed: e.completed,
                        onComplete: _savingCompletion.contains(e.id) ? null : () => _toggleCompletion(e),
                        onBell: () => toggleMealReminder(context, e),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                context.l10n.kitMealFindSomething,
                style: TextStyle(
                    color: TColor.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w700),
              ),
            ),
            SizedBox(
              height: media.width * 0.55,
              child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  scrollDirection: Axis.horizontal,
                  itemCount: findEatArr.length,
                  itemBuilder: (context, index) {
                    var fObj = findEatArr[index] as Map? ?? {};
                    void open() => openAddFood(context, '${fObj["slot"]}', _today);
                    return InkWell(
                      onTap: open,
                      child: FindEatCell(
                        fObj: fObj,
                        index: index,
                        onPressed: open,
                      ),
                    );
                  }),
            ),
            SizedBox(
              height: media.width * 0.05,
            ),
          ],
        ),
      ),
    );
  }

  List<LineChartBarData> get lineBarsData1 => [
        lineChartBarData1_1,
      ];

  LineChartBarData get lineChartBarData1_1 => LineChartBarData(
        isCurved: true,
        gradient: LinearGradient(colors: [
          TColor.primaryColor2,
          TColor.primaryColor1,
        ]),
        barWidth: 2,
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: true,
          getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
            radius: 3,
            color: Colors.white,
            strokeWidth: 1,
            strokeColor: TColor.primaryColor2,
          ),
        ),
        belowBarData: BarAreaData(show: false),
        // % mục tiêu kcal/ngày, chặn ở 110 cho vừa trục.
        spots: [
          for (final (i, k) in MealStore.kcalLastDays(MealStore.meals.value, _today, _days).indexed)
            FlSpot(i + 1.0, (k * 100 / MealStore.target.kcal).clamp(0, 110).toDouble()),
        ],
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
          color: TColor.gray,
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
      color: TColor.gray,
      fontSize: 12,
    );
    // x = 1.._days, x cuối là hôm nay. Tuần: tên thứ; tháng: ngày trong tháng, cách 5 điểm.
    final i = value.toInt();
    final d = _today.subtract(Duration(days: _days - i));
    final l = context.l10n;
    final Widget text = i < 1 || i > _days || (_days > 7 && (_days - i) % 5 != 0)
        ? const Text('')
        : Text(
            _days == 7
                ? [l.kitMealMon, l.kitMealTue, l.kitMealWed, l.kitMealThu, l.kitMealFri, l.kitMealSat, l.kitMealSun][d.weekday - 1]
                : '${d.day}',
            style: style);

    return SideTitleWidget(
      meta: meta,
      space: 10,
      child: text,
    );
  }
}
