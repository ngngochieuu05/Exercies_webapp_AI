import 'package:exercies_app_vlm/controllers/home_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('load fills state from injected loaders', () async {
    final c = HomeController(
      loadLogs: () async => [],
      loadNames: () async => {'e1': 'Squat'},
      loadDaily: () async => const HomeDaily(waterMl: 500, heartRate: 70),
    );
    expect(c.loading, isTrue);
    await c.load();
    expect(c.loading, isFalse);
    expect(c.failed, isFalse);
    expect(c.daily.waterMl, 500);
    expect(c.exerciseNames['e1'], 'Squat');
    expect(c.history[6]?.heartRate, 70);
    c.dispose();
  });

  test('failed daily load sets error flags; demo toggle swaps metrics', () async {
    final c = HomeController(
      loadLogs: () async => throw Exception('x'),
      loadNames: () async => {},
      loadDaily: () async => throw Exception('y'),
    );
    await c.load();
    expect(c.failed, isTrue);
    expect(c.dailyFailed, isTrue);
    expect(c.displayDaily.waterMl, isNull);
    c.toggleDemoMetrics();
    expect(c.displayDaily.waterMl, 1800);
    c.dispose();
  });
}
