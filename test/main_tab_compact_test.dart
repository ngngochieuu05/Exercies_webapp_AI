import 'package:exercies_app_vlm/kit/common_widget/tab_button.dart';
import 'package:exercies_app_vlm/kit/view/main_tab/main_tab_view.dart';
import 'package:exercies_app_vlm/kit/view/home/home_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

void main() {
  testWidgets('Thanh điều hướng không tràn trên điện thoại 360dp', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(home: const MainTabView(), textScale: 1.3));
    await tester.pump();
    expect(tester.takeException(), isNull);
    for (var tab = 1; tab < 4; tab++) {
      await tester.tap(find.byType(TabButton).at(tab));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'tab $tab');
    }
  });

  testWidgets('Đổi tab rồi quay lại giữ nguyên trạng thái Home', (tester) async {
    await tester.pumpWidget(testApp(home: const MainTabView()));
    final homeState = tester.state(find.byType(HomeView));

    await tester.tap(find.byType(TabButton).at(1));
    await tester.pump();
    expect(find.byType(HomeView, skipOffstage: false), findsOneWidget);

    await tester.tap(find.byType(TabButton).at(0));
    await tester.pump();
    expect(tester.state(find.byType(HomeView)), same(homeState));
  });
}
