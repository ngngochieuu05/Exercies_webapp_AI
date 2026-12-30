import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';
import 'package:exercies_app_vlm/core/a2ui/a2ui.dart';
import 'package:exercies_app_vlm/core/theme.dart';
import 'package:exercies_app_vlm/core/theme_mode.dart';
import 'package:exercies_app_vlm/views/kit_app.dart';
import 'package:exercies_app_vlm/main.dart';
import 'package:exercies_app_vlm/views/ui/ui.dart';
import 'package:exercies_app_vlm/models/exercise.dart';

final _ex = Exercise.fromJson({
  'id': '0001',
  'name': '3/4 sit-up',
  'category': 'waist',
  'body_part': 'waist',
  'equipment': 'body weight',
  'instructions': {'en': 'Lie flat', 'vi': 'Nằm thẳng'},
  'muscle_group': 'abs',
  'secondary_muscles': ['hips'],
  'target': 'abs',
  'image': null,
  'gif_url': null,
});

List<String> _msgs() => [
      jsonEncode({'createSurface': {'surfaceId': 's', 'catalogId': 'c'}}),
      jsonEncode({
        'updateComponents': {
          'surfaceId': 's',
          'components': [
            {'id': 'root', 'component': 'Card', 'child': 'col'},
            {'id': 'col', 'component': 'Column', 'children': ['t', 'b']},
            {'id': 't', 'component': 'Text', 'text': 'Xin chào', 'variant': 'subtitle'},
            {
              'id': 'b',
              'component': 'Button',
              'text': 'Báo cáo hoàn thành',
              'action': {
                'event': {'name': 'complete_exercise', 'context': {'exerciseId': 'push_up'}}
              }
            },
          ]
        }
      }),
    ];

void main() {
  _themeTests();
  test('parse Exercise', () {
    expect(_ex.bodyPart, 'waist');
    expect(_ex.instructions['vi'], 'Nằm thẳng');
    expect(_ex.secondaryMuscles, ['hips']);
    expect(_ex.gifUrl, isNull);
  });

  test('A2uiSurface xử lý createSurface/updateComponents', () {
    final s = A2uiSurface();
    for (final m in _msgs()) {
      s.process(m);
    }
    expect(s.surfaceId, 's');
    expect(s.hasRoot, isTrue);
    expect(s.comps.length, 4);
  });

  testWidgets('A2uiView hiển thị và phát sự kiện nút', (tester) async {
    final s = A2uiSurface();
    for (final m in _msgs()) {
      s.process(m);
    }
    String? ev;
    Map? ctx;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: A2uiView(surface: s, onEvent: (n, c) => (ev, ctx) = (n, c)))));
    expect(find.text('Xin chào'), findsOneWidget);
    await tester.tap(find.text('Báo cáo hoàn thành'));
    expect(ev, 'complete_exercise');
    expect(ctx, {'exerciseId': 'push_up'});
  });

}

void _themeTests() {
  for (final (name, theme) in [('sáng', lightTheme), ('tối', darkTheme)]) {
    testWidgets('dựng được ở theme $name', (tester) async {
      await tester.pumpWidget(testApp(
          theme: theme,
          home: Scaffold(
              body: Column(children: [
            const StateMessage(text: 'Lỗi', isError: true),
            GradientButton(onPressed: () {}, child: const Text('Nút')),
          ]))));
      expect(find.text('Nút'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('FitApp mở vào màn đầu của kit', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FitApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(KitApp), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('đổi chế độ giao diện và lưu lại', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FitApp());
    Brightness b() => Theme.of(tester.element(find.byType(KitApp))).brightness;
    setThemeMode(ThemeMode.dark);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(b(), Brightness.dark);
    await tester.runAsync(() => setThemeMode(ThemeMode.light));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(b(), Brightness.light);
    expect((await tester.runAsync(SharedPreferences.getInstance))!.getString('theme_mode'), 'light');
    themeMode.value = ThemeMode.system;
  });
}
