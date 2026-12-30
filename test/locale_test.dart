import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/models/api_service.dart';
import 'package:exercies_app_vlm/features/pose/pose_rule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => localeMode.value = null);

  testWidgets('đổi ngôn ngữ: locale được lưu', (tester) async {
    await tester.runAsync(() => setLocaleMode(const Locale('en')));
    expect((await tester.runAsync(SharedPreferences.getInstance))!.getString('locale'), 'en');
    await tester.runAsync(() => setLocaleMode(null));
    expect((await tester.runAsync(SharedPreferences.getInstance))!.containsKey('locale'), isFalse);
  });

  test('loadLocaleMode đọc lại giá trị đã lưu', () async {
    SharedPreferences.setMockInitialValues({'locale': 'vi'});
    await loadLocaleMode();
    expect(localeMode.value, const Locale('vi'));
    expect(appLang, 'vi');
  });

  test('luật pose chọn nội dung theo locale', () {
    final r = PoseRule.fromJson({
      'exercise_id': '1', 'label': 'Hít đất', 'label_en': 'Push-up',
      'primary': {'name': 'k', 'triplets': [[1, 2, 3]], 'down_threshold': 90, 'up_threshold': 150},
      'checks': [{'name': 'c', 'triplet': [1, 2, 3], 'message_vi': 'vi', 'message_en': 'en'}],
      'steps_vi': ['a'], 'steps_en': ['b'], 'tips_vi': ['x'],
    });
    localeMode.value = const Locale('en');
    expect(r.displayLabel, 'Push-up');
    expect(r.steps, ['b']);
    expect(r.checks.single.message, 'en');
    expect(r.tips, ['x']); // thiếu tips_en -> rơi về vi
    localeMode.value = const Locale('vi');
    expect(r.displayLabel, 'Hít đất');
    expect(r.steps, ['a']);
    expect(r.checks.single.message, 'vi');
  });

  test('hệ thống không phải vi/en thì dùng en', () {
    localeMode.value = const Locale('fr');
    expect(appLang, 'en');
    expect(ApiService.parseExercises([]), isEmpty);
  });
}
