import 'package:exercies_app_vlm/data/session.dart';
import 'package:exercies_app_vlm/data/personal_plan.dart';
import 'package:exercies_app_vlm/data/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('luồng: giới thiệu -> khách nhập hồ sơ -> tạo kế hoạch -> trang chủ; đăng nhập lại giữ dữ liệu', () async {
    SharedPreferences.setMockInitialValues({});
    expect(Session.configured, isFalse); // test không có khóa Supabase

    await Session.init();
    expect(Session.stage.value, AppStage.intro);

    await Session.finishIntro();
    expect(Session.stage.value, AppStage.signedOut);
    expect(Session.userId, isNull);

    await Session.continueAsGuest();
    final id = Session.userId;
    expect(id, startsWith('guest-'));
    expect(Session.stage.value, AppStage.needsProfile);

    // Thiếu mục tiêu thì chưa đủ.
    await ProfileStore.save(const UserProfile(heightCm: 170, weightKg: 60, birthYear: 2000));
    expect(Session.stage.value, AppStage.needsProfile);
    await ProfileStore.save(ProfileStore.profile.value.copyWith(goal: 'lose_fat'));
    expect(Session.stage.value, AppStage.needsPlan);
    await PersonalPlanStore.save(id!, const PlanPreferences());
    Session.refreshPlanStage();
    expect(Session.stage.value, AppStage.ready);

    await Session.signOut();
    expect(Session.stage.value, AppStage.signedOut);
    expect(ProfileStore.profile.value.isComplete, isFalse);

    await Session.continueAsGuest();
    expect(Session.userId, id);
    expect(Session.stage.value, AppStage.ready);
    expect(ProfileStore.profile.value.goal, 'lose_fat');
    expect(PersonalPlanStore.current?.weekdays, [1, 3, 5]);
  });

  test('đăng ký/đăng nhập báo chưa cấu hình khi thiếu khóa Supabase', () async {
    expect(
      () => Session.signIn('a@b.co', '123456'),
      throwsA(isA<AuthException2>().having((e) => e.code, 'code', AuthError.notConfigured)),
    );
  });
}
