import 'package:exercies_app_vlm/models/profile_extras.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProfileExtras.resetForTest('guest-test');
  });

  test('logWeight ghi đè cùng ngày và sắp xếp cũ nhất trước', () async {
    await ProfileExtras.logWeight(70, day: DateTime(2026, 1, 5));
    await ProfileExtras.logWeight(69, day: DateTime(2026, 1, 1));
    await ProfileExtras.logWeight(68.5, day: DateTime(2026, 1, 5));
    final w = ProfileExtras.weights.value;
    expect(w.map((e) => e.kg), [69, 68.5]);
    expect(w.first.key, '2026-01-01');
  });

  test('deleteWeight xóa đúng bản ghi', () async {
    await ProfileExtras.logWeight(70, day: DateTime(2026, 1, 1));
    await ProfileExtras.deleteWeight(ProfileExtras.weights.value.first);
    expect(ProfileExtras.weights.value, isEmpty);
  });

  test('setWeeklyGoal giới hạn 1..7', () async {
    await ProfileExtras.setWeeklyGoal(12);
    expect(ProfileExtras.weeklyGoal.value, 7);
  });
}
