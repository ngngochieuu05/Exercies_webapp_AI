import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';
import 'package:exercies_app_vlm/kit/view/main_tab/main_tab_view.dart';
import 'package:exercies_app_vlm/kit/view/profile/profile_view.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('nhãn tab MainTab đổi theo ngôn ngữ', (tester) async {
    await tester.pumpWidget(testApp(home: const MainTabView(), lang: 'en'));
    expect(find.text('Home'), findsOneWidget);
    await tester.pumpWidget(testApp(home: const MainTabView(), lang: 'vi'));
    await tester.pump();
    expect(find.text('Trang chủ'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Profile: chọn ngôn ngữ trong hộp thoại', (tester) async {
    await tester.pumpWidget(testApp(home: const ProfileView(), lang: 'en'));
    final row = find.textContaining('Language');
    await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếng Việt').last);
    await tester.pumpAndSettle();
    expect(localeMode.value, const Locale('vi'));
  });
}
