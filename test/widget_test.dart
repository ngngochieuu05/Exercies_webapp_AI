import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';
import 'package:exercies_app_vlm/core/a2ui/a2ui.dart';
import 'package:exercies_app_vlm/core/theme.dart';
import 'package:exercies_app_vlm/core/theme_mode.dart';
import 'package:exercies_app_vlm/kit/kit_app.dart';
import 'package:exercies_app_vlm/main.dart';
import 'package:exercies_app_vlm/ui/ui.dart';
import 'package:exercies_app_vlm/data/exercise.dart';
import 'package:exercies_app_vlm/features/exercises/exercise_card.dart';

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

  for (final (lang, cat, eq) in [('vi', 'Cơ bụng / Vòng eo', 'Trọng lượng cơ thể'), ('en', 'Abs / Waist', 'Body weight')]) {
    testWidgets('nhãn danh mục / thiết bị ($lang)', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(testApp(lang: lang, home: Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      })));
      expect(categoryLabel(ctx, _ex), cat);
      expect(equipmentLabel(ctx, _ex), eq);
    });
  }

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

  testWidgets('ExerciseCard mở rộng hiện hướng dẫn tiếng Việt', (tester) async {
    await tester.pumpWidget(testApp(theme: darkTheme, home: Scaffold(body: ExerciseCard(exercise: _ex))));
    expect(find.text('Nhóm cơ: Abs'), findsOneWidget);
    expect(find.text('Nằm thẳng'), findsNothing);
    await tester.tap(find.text('3/4 sit-up'));
    await tester.pumpAndSettle();
    expect(find.text('Nằm thẳng'), findsOneWidget);
  });
}

void _themeTests() {
  for (final (name, theme) in [('sáng', lightTheme), ('tối', darkTheme)]) {
    testWidgets('dựng được ở theme $name', (tester) async {
      await tester.pumpWidget(testApp(
          theme: theme,
          home: Scaffold(
              body: Column(children: [
            ExerciseCard(exercise: _ex),
            const StateMessage(text: 'Lỗi', isError: true),
            GradientButton(onPressed: () {}, child: const Text('Nút')),
          ]))));
      expect(find.text('Nút'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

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
