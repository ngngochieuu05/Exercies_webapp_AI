import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';

/// Biểu đồ cột: [values][i] = số rep của ngày [days][i].
class RepChart extends StatelessWidget {
  final List<DateTime> days;
  final List<int> values;
  const RepChart({super.key, required this.days, required this.values});

  @override
  Widget build(BuildContext context) {
    final f = context.fit;
    final step = (days.length / 6).ceil();
    final wide = days.length <= 7;
    return SizedBox(
      height: 180,
      child: BarChart(BarChartData(
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(color: f.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              getTitlesWidget: (v, m) => v == m.max
                  ? const SizedBox.shrink()
                  : SideTitleWidget(
                      meta: m, child: Text('${v.toInt()}', style: TextStyle(color: f.muted, fontSize: 10))),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, m) {
                final i = v.toInt();
                if (i % step != 0 || i >= days.length) return const SizedBox.shrink();
                return SideTitleWidget(
                    meta: m,
                    child: Text('${days[i].day}/${days[i].month}', style: TextStyle(color: f.muted, fontSize: 10)));
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => f.cardAlt,
            getTooltipItem: (g, _, r, _) =>
                BarTooltipItem('${r.toY.toInt()} rep', TextStyle(color: f.text, fontWeight: FontWeight.w700)),
          ),
        ),
        barGroups: [
          for (var i = 0; i < values.length; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: values[i].toDouble(),
                width: wide ? 16 : 6,
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                    begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: f.gradient),
              ),
            ]),
        ],
      )),
    );
  }
}
