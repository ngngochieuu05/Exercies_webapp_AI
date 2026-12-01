import 'package:exercies_app_vlm/kit/view/on_boarding/on_boarding_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

void main() {
  testWidgets('Nút tiếp chỉ chuyển một trang khi bấm nhanh', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(testApp(home: const OnBoardingView(), textScale: 1.3));
    final pageView = tester.widget<PageView>(find.byType(PageView));
    expect(pageView.controller!.page, 0);

    await tester.tap(find.byIcon(Icons.navigate_next));
    await tester.tap(find.byIcon(Icons.navigate_next));
    await tester.pumpAndSettle();

    expect(pageView.controller!.page, 1);
    expect(tester.takeException(), isNull);
  });
}
