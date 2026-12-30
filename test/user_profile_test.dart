import 'package:exercies_app_vlm/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('avatarPath: lưu/đọc cục bộ, không gửi lên backend', () {
    const p = UserProfile(name: 'A', avatarPath: '/docs/avatar_u1_1.jpg');
    expect(UserProfile.fromJson(p.toLocalJson()).avatarPath, '/docs/avatar_u1_1.jpg');
    expect(p.toJson().containsKey('avatar_path'), isFalse);
    expect(UserProfile.fromJson(p.toJson()).avatarPath, isNull);
    expect(p.copyWith(goal: 'stay_fit').avatarPath, '/docs/avatar_u1_1.jpg');
  });
}
