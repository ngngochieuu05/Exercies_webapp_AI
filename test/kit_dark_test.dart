import 'package:exercies_app_vlm/core/theme_mode.dart';
import 'package:exercies_app_vlm/views/common/colo_extension.dart';
import 'package:exercies_app_vlm/views/kit_app.dart';
import 'package:exercies_app_vlm/views/profile/profile_pages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() {
    themeMode.value = ThemeMode.system;
    TColor.dark = false;
  });

  test('TColor đổi màu nền/chữ theo cờ dark, giữ màu thương hiệu', () {
    TColor.dark = false;
    final light = [TColor.white, TColor.black, TColor.gray, TColor.lightGray, TColor.card];
    final brand = TColor.primaryColor1;
    TColor.dark = true;
    final dark = [TColor.white, TColor.black, TColor.gray, TColor.lightGray, TColor.card];
    for (var i = 0; i < light.length; i++) {
      expect(dark[i], isNot(light[i]));
    }
    expect(TColor.primaryColor1, brand);
  });

  testWidgets('KitApp dựng lại khi đổi themeMode', (tester) async {
    themeMode.value = ThemeMode.dark;
    await tester.pumpWidget(testApp(home: const KitApp()));
    await tester.pump();
    expect(TColor.dark, isTrue);
    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor, TColor.white);
    themeMode.value = ThemeMode.light;
    await tester.pump();
    expect(TColor.dark, isFalse);
    expect(tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor, Colors.white);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cài đặt: chọn giao diện tối', (tester) async {
    await tester.pumpWidget(testApp(home: const SettingsView(), lang: 'en'));
    await tester.tap(find.byType(DropdownButton<ThemeMode>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark').last);
    await tester.pumpAndSettle();
    expect(themeMode.value, ThemeMode.dark);
  });
}
