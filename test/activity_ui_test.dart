import 'package:exercies_app_vlm/data/activity_store.dart';
import 'package:exercies_app_vlm/kit/view/meal_planner/meal_planner_view.dart';
import 'package:exercies_app_vlm/kit/view/meal_planner/meal_schedule_view.dart';
import 'package:exercies_app_vlm/kit/view/sleep_tracker/sleep_schedule_view.dart';
import 'package:exercies_app_vlm/kit/view/sleep_tracker/sleep_tracker_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, Widget w) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(home: w));
    await tester.pumpAndSettle(const Duration(seconds: 4));
  }

  testWidgets('Giấc ngủ: trống thì báo chưa có dữ liệu; có lịch + nhật ký thì hiện', (tester) async {
    await pump(tester, const SleepTrackerView());
    expect(find.text('Chưa ghi giấc ngủ nào trong 7 ngày qua'), findsOneWidget);
    expect(find.text('Chưa có lịch ngủ. Bấm + để thêm.'), findsOneWidget);

    await SleepStore.saveAlarm(const SleepAlarm(id: 'a', bedHour: 22, sleepMinutes: 480));
    await SleepStore.logSleep(SleepEntry(DateTime.now(), 450));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.text('7 giờ 30 phút'), findsOneWidget); // đêm qua
    expect(find.textContaining('22:00'), findsOneWidget);
    expect(find.textContaining('06:00'), findsOneWidget);

    await pump(tester, const SleepScheduleView());
    expect(find.textContaining('94%'), findsOneWidget); // 480 / 510
  });

  testWidgets('Bữa ăn: món hôm nay, tổng theo bữa, xóa', (tester) async {
    final now = DateTime.now();
    await MealStore.save(MealEntry(
        id: 'm1', name: 'Salad', image: 'assets/kit/img/salad.png', slot: 'lunch',
        at: DateTime(now.year, now.month, now.day, 12), kcal: 150));
    await pump(tester, const MealPlannerView());
    expect(find.textContaining('Salad | 150 kCal'), findsOneWidget);

    await pump(tester, const MealScheduleView());
    expect(find.text('1 món | 150 kcal'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<int>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa').last);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(MealStore.meals.value, isEmpty);
  });
}
