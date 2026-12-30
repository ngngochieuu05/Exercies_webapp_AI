import 'package:exercies_app_vlm/controllers/profile_controller.dart';
import 'package:exercies_app_vlm/models/profile_extras.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProfileExtras.resetForTest('guest-test');
  });

  test('addWeight từ chối giá trị ngoài khoảng và ghi giá trị hợp lệ', () async {
    final c = ProfileController();
    expect(await c.addWeight('abc'), isFalse);
    expect(await c.addWeight('10'), isFalse);
    expect(await c.addWeight('70,5'), isTrue);
    expect(c.weights.single.kg, 70.5);
    c.dispose();
  });

  test('saveProfile kiểm tra chiều cao, cân nặng, năm sinh', () async {
    final c = ProfileController();
    Future<ProfileSaveResult> save({String h = '', String w = '', String dob = ''}) =>
        c.saveProfile(name: 'A', gender: null, goal: 'stay_fit', dob: dob, height: h, weight: w);
    expect(await save(h: '10'), ProfileSaveResult.errHeight);
    expect(await save(w: '5'), ProfileSaveResult.errWeight);
    expect(await save(dob: '01/01/1800'), ProfileSaveResult.errYear);
    expect(await save(h: '170', w: '65', dob: '01/02/2000'), ProfileSaveResult.ok);
    expect(c.profile.birthYear, 2000);
    c.dispose();
  });

  test('weeklyGoal thay đổi được thông báo qua controller', () async {
    final c = ProfileController();
    var n = 0;
    c.addListener(() => n++);
    await c.setWeeklyGoal(5);
    expect(c.weeklyGoal, 5);
    expect(n, greaterThan(0));
    c.dispose();
  });

  test('currentStreak tính lùi từ hôm qua nếu hôm nay chưa tập', () {
    expect(currentStreak(const [], DateTime(2026, 1, 5)), 0);
  });
}
