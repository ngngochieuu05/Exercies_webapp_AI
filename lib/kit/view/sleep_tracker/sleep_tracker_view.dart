import 'package:exercies_app_vlm/kit/view/sleep_tracker/sleep_schedule_view.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/data/activity_store.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/round_button.dart';

class SleepTrackerView extends StatefulWidget {
  const SleepTrackerView({super.key});

  @override
  State<SleepTrackerView> createState() => _SleepTrackerViewState();
}

class _SleepTrackerViewState extends State<SleepTrackerView> {
  List<int> showingTooltipOnSpots = [];
  final _today = dayOf(DateTime.now());

  @override
  void initState() {
    super.initState();
    SleepStore.load();
  }

  /// Ghi giấc ngủ đêm qua: chọn giờ đi ngủ rồi giờ thức dậy (sáng nay).
  Future<void> _logSleep() async {
    final l = context.l10n;
    final bed = await showTimePicker(
        context: context, helpText: l.kitSleepBedtime, initialTime: const TimeOfDay(hour: 22, minute: 0));
    if (bed == null || !mounted) return;
    final wake = await showTimePicker(
        context: context, helpText: l.kitActWakeUp, initialTime: const TimeOfDay(hour: 6, minute: 0));
    if (wake == null) return;
    final min = ((wake.hour * 60 + wake.minute) - (bed.hour * 60 + bed.minute)) % 1440;
    try {
      await SleepStore.logSleep(SleepEntry(_today, min));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không lưu được giấc ngủ. Kiểm tra giờ và kết nối.')));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: Listenable.merge([SleepStore.alarms, SleepStore.entries, SleepStore.error]),
      builder: (context, _) => _build(context));

  Widget _build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final week = SleepStore.lastWeek(SleepStore.entries.value, _today);
    final hasData = week.any((m) => m != null);
    final lastNight = week.last;
    final tooltipsOnBar = lineBarsData1[0];
    showingTooltipOnSpots.removeWhere((i) => i >= tooltipsOnBar.spots.length);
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
          context.l10n.kitSleepTrackerTitle,
          style: TextStyle(
              color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          PopupMenuButton<int>(
            onSelected: (v) => v == 0
                ? _logSleep()
                : Navigator.push(context, MaterialPageRoute(builder: (_) => const SleepScheduleView())),
            itemBuilder: (_) => [
              PopupMenuItem(value: 0, child: Text(context.l10n.kitActLogSleep)),
              PopupMenuItem(value: 1, child: Text(context.l10n.kitSleepScheduleTitle)),
            ],
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: TColor.lightGray,
                  borderRadius: BorderRadius.circular(10)),
              child: Image.asset(
                "assets/kit/img/more_btn.png",
                width: 15,
                height: 15,
                fit: BoxFit.contain,
              ),
            ),
          )
        ],
      ),
      backgroundColor: TColor.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (SleepStore.error.value != null) Text(SleepStore.error.value!, style: const TextStyle(color: Colors.red)),
                  if (!hasData)
                    Container(
                      height: media.width * 0.5,
                      width: double.maxFinite,
                      alignment: Alignment.center,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(context.l10n.kitActNoSleepData, style: TextStyle(color: TColor.gray, fontSize: 12)),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: 150,
                          height: 35,
                          child: RoundButton(title: context.l10n.kitActLogSleep, fontSize: 12, onPressed: _logSleep),
                        ),
                      ]),
                    )
                  else
                  Container(
                      padding: const EdgeInsets.only(left: 15),
                      height: media.width * 0.5,
                      width: double.maxFinite,
                      child: LineChart(
                        LineChartData(
                          showingTooltipIndicators:
                              showingTooltipOnSpots.map((index) {
                            return ShowingTooltipIndicators([
                              LineBarSpot(
                                tooltipsOnBar,
                                lineBarsData1.indexOf(tooltipsOnBar),
                                tooltipsOnBar.spots[index],
                              ),
                            ]);
                          }).toList(),
                          lineTouchData: LineTouchData(
                            enabled: true,
                            handleBuiltInTouches: false,
                            touchCallback: (FlTouchEvent event,
                                LineTouchResponse? response) {
                              if (response == null ||
                                  response.lineBarSpots == null) {
                                return;
                              }
                              if (event is FlTapUpEvent) {
                                final spotIndex =
                                    response.lineBarSpots!.first.spotIndex;
                                showingTooltipOnSpots.clear();
                                setState(() {
                                  showingTooltipOnSpots.add(spotIndex);
                                });
                              }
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
                                      strokeWidth: 1,
                                      strokeColor: TColor.primaryColor2,
                                    ),
                                  ),
                                );
                              }).toList();
                            },
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipColor: (_) => TColor.secondaryColor1,
                              tooltipBorderRadius: BorderRadius.circular(5),
                              getTooltipItems:
                                  (List<LineBarSpot> lineBarsSpot) {
                                return lineBarsSpot.map((lineBarSpot) {
                                  return LineTooltipItem(
                                    context.l10n.kitSleepHours(lineBarSpot.y.toInt()),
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
                          maxX: 7,
                          minY: -0.01,
                          maxY: 12.01,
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
                            horizontalInterval: 2,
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
                    width: double.maxFinite,
                    height: media.width * 0.4,
                    decoration: BoxDecoration(
                        gradient: LinearGradient(colors: TColor.primaryG),
                        borderRadius: BorderRadius.circular(20)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 15,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              context.l10n.kitSleepLastNight,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              lastNight == null
                                  ? context.l10n.kitActNoData
                                  : context.l10n.kitSleepHm(lastNight ~/ 60, lastNight % 60),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                          const Spacer(),
                          Image.asset(
                            "assets/kit/img/SleepGraph.png",
                            width: double.maxFinite,
                          )
                        ]),
                  ),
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
                          context.l10n.kitSleepDaily,
                          style: TextStyle(
                              color: TColor.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w700),
                        ),
                        SizedBox(
                          width: 70,
                          height: 25,
                          child: RoundButton(
                            title: context.l10n.kitSleepCheck,
                            type: RoundButtonType.bgGradient,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const SleepScheduleView(),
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
                  Text(
                    context.l10n.kitSleepTodaySchedule,
                    style: TextStyle(
                        color: TColor.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                  ),
                  SizedBox(
                    height: media.width * 0.03,
                  ),
                  ...() {
                    final rows = sleepRows(context, SleepStore.alarms.value, DateTime.now());
                    return rows.isEmpty
                        ? [Text(context.l10n.kitActNoAlarm, style: TextStyle(color: TColor.gray, fontSize: 12))]
                        : rows;
                  }(),
                ],
              ),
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
        dotData: FlDotData(show: false),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(colors: [
            TColor.primaryColor2,
            TColor.white,
          ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        // Ngày chưa ghi thì bỏ trống (không vẽ điểm 0 giả).
        spots: [
          for (final (i, m) in SleepStore.lastWeek(SleepStore.entries.value, _today).indexed)
            if (m != null) FlSpot(i + 1.0, m / 60),
        ],
      );

  SideTitles get rightTitles => SideTitles(
        getTitlesWidget: rightTitleWidgets,
        showTitles: true,
        interval: 2,
        reservedSize: 40,
      );

  Widget rightTitleWidgets(double value, TitleMeta meta) {
    final v = value.round();
    if (v % 2 != 0 || v < 0 || v > 12) return Container();
    final text = '${v}h';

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
    // x = 1..7 là 7 ngày gần nhất, x = 7 là hôm nay.
    final i = value.toInt();
    final text = i < 1 || i > 7
        ? const Text('')
        : Text(weekdayShort(context.l10n, _today.subtract(Duration(days: 7 - i)).weekday), style: style);

    return SideTitleWidget(
      meta: meta,
      space: 10,
      child: text,
    );
  }
}
