import 'package:exercies_app_vlm/models/activity_store.dart';
import 'package:exercies_app_vlm/features/timer/countdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('SleepAlarm', () {
    test('giờ báo thức qua nửa đêm', () {
      const a = SleepAlarm(id: '1', bedHour: 22, bedMinute: 30, sleepMinutes: 510);
      expect((a.wakeHour, a.wakeMinute), (7, 0));
    });

    test('lần đi ngủ kế tiếp chỉ rơi vào thứ được chọn', () {
      const a = SleepAlarm(id: '1', bedHour: 22, days: [1]); // chỉ thứ Hai
      final now = DateTime(2026, 11, 27, 23); // thứ Sáu
      final next = a.nextBedtime(now);
      expect(next.weekday, DateTime.monday);
      expect(next, DateTime(2026, 11, 30, 22));
      expect(a.nextWake(now), DateTime(2026, 12, 1, 6));
    });

    test('lưu, sửa, xóa và đọc lại', () async {
      await SleepStore.saveAlarm(const SleepAlarm(id: 'a', bedHour: 21));
      await SleepStore.saveAlarm(const SleepAlarm(id: 'a', bedHour: 23, enabled: false));
      await SleepStore.saveAlarm(const SleepAlarm(id: 'b'));
      await SleepStore.load();
      expect(SleepStore.alarms.value.length, 2);
      final a = SleepStore.alarms.value.firstWhere((x) => x.id == 'a');
      expect((a.bedHour, a.enabled), (23, false));
      await SleepStore.removeAlarm('b');
      await SleepStore.load();
      expect(SleepStore.alarms.value.map((x) => x.id), ['a']);
    });
  });

  test('lastWeek: ngày không ghi là null, cùng ngày ghi đè', () async {
    final today = DateTime(2026, 11, 27);
    await SleepStore.logSleep(SleepEntry(today, 400));
    await SleepStore.logSleep(SleepEntry(today, 450));
    await SleepStore.logSleep(SleepEntry(today.subtract(const Duration(days: 2)), 480));
    await SleepStore.logSleep(SleepEntry(today.subtract(const Duration(days: 10)), 300)); // ngoài 7 ngày
    await SleepStore.load();
    expect(SleepStore.lastWeek(SleepStore.entries.value, today), [null, null, null, null, 480, null, 450]);
  });

  test('MealStore: theo ngày/bữa, tổng dinh dưỡng, kcal các ngày, xóa', () async {
    final d = DateTime(2026, 11, 27);
    await MealStore.save(MealEntry(id: '1', name: 'A', image: '', slot: 'lunch', at: d.add(const Duration(hours: 12)), kcal: 300, protein: 20));
    await MealStore.save(MealEntry(id: '2', name: 'B', image: '', slot: 'breakfast', at: d.add(const Duration(hours: 7)), kcal: 200, fat: 5));
    await MealStore.save(MealEntry(id: '3', name: 'C', image: '', slot: 'lunch', at: d.subtract(const Duration(hours: 1)), kcal: 100));
    await MealStore.load();
    final all = MealStore.meals.value;
    expect(MealStore.forDay(all, d).map((e) => e.name), ['B', 'A']);
    expect(MealStore.forDay(all, d, slot: 'lunch').map((e) => e.name), ['A']);
    final t = MealTotals.of(MealStore.forDay(all, d));
    expect((t.kcal, t.protein, t.fat), (500, 20, 5));
    expect(MealStore.kcalLastDays(all, d, 3), [0, 100, 500]);
    await MealStore.remove('1');
    await MealStore.load();
    expect(MealStore.meals.value.map((e) => e.id).toSet(), {'2', '3'});
  });

  test('Countdown: đếm, dừng ở 0, đặt lại', () {
    final c = Countdown(3);
    c.tick();
    expect((c.remaining, c.finished), (2, false));
    c.tick();
    c.tick();
    c.tick();
    expect((c.remaining, c.finished, c.running), (0, true, false));
    expect(c.progress, 1);
    c.reset(90);
    expect((c.total, c.remaining), (90, 90));
    expect(mmss(c.remaining), '01:30');
    c.dispose();
  });
}
