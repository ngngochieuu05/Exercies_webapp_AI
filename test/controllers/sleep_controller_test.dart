import 'package:exercies_app_vlm/controllers/sleep_controller.dart';
import 'package:exercies_app_vlm/models/activity_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeGateway implements SleepReminderGateway {
  final cancelled = <int>[];
  final once_ = <int>[];
  final weekly_ = <int>[];
  @override
  int idFor(String key, int range) => 1000;
  @override
  Future<void> cancel(Iterable<int> ids) async => cancelled.addAll(ids);
  @override
  Future<void> once(int id, String title, String body, DateTime at, {bool vibrate = true}) async => once_.add(id);
  @override
  Future<void> weekly(int id, String title, String body, DateTime first, {bool vibrate = true}) async =>
      weekly_.add(id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SleepStore.alarms.value = const [];
    SleepStore.entries.value = const [];
  });

  test('sleepDuration wraps past midnight', () {
    expect(SleepController.sleepDuration(22, 0, 6, 0), 480);
    expect(SleepController.sleepDuration(1, 0, 7, 30), 390);
  });

  test('guest: log sleep updates state and notifies', () async {
    final c = SleepController(reminders: _FakeGateway());
    var n = 0;
    c.addListener(() => n++);
    expect(c.hasData, isFalse);
    expect(await c.logSleep(22, 0, 6, 0), isTrue);
    expect(c.hasData, isTrue);
    expect(c.lastNight, 480);
    expect(n, greaterThan(0));
    c.dispose();
  });

  test('alarms sorted by bedtime and tonight picks enabled earliest', () async {
    final c = SleepController(reminders: _FakeGateway());
    final day = DateTime(2026, 12, 4);
    SleepStore.alarms.value = [
      SleepAlarm(id: 'b', bedHour: 23, days: const [], onceDate: day),
      SleepAlarm(id: 'a', bedHour: 21, days: const [], onceDate: day, enabled: false),
      SleepAlarm(id: 'c', bedHour: 22, days: const [], onceDate: day),
    ];
    expect(c.alarmsOn(day).map((e) => e.id), ['a', 'c', 'b']);
    expect(c.tonight(day)!.id, 'c');
    c.dispose();
  });
}
