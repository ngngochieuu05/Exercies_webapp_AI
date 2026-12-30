import 'package:flutter_test/flutter_test.dart';
import 'package:exercies_app_vlm/models/home_repository.dart';

void main() {
  test('Unknown metrics stay null, explicit zero and targets round trip', () {
    final empty = HomeDaily.fromJson({});
    expect(empty.heartRate, isNull);
    expect(empty.sleepMinutes, isNull);
    expect(empty.caloriesBurned, isNull);
    final saved = HomeDaily.fromJson(
      const HomeDaily(
        waterMl: 0,
        heartRate: 72,
        waterTargetMl: 2300,
        workoutTargetMinutes: 45,
      ).toJson(),
    );
    expect(saved.waterMl, 0);
    expect(saved.heartRate, 72);
    expect(saved.waterTargetMl, 2300);
    expect(saved.workoutTargetMinutes, 45);
    expect(HomeRepository.dayKey(DateTime(2026, 1, 2, 23)), '2026-01-02');
  });
}
