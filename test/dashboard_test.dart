import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:exercies_app_vlm/core/theme.dart';
import 'package:exercies_app_vlm/data/workout_log.dart';
import 'package:exercies_app_vlm/features/dashboard/dashboard_screen.dart';

void main() {
  final now = DateTime.now().toIso8601String();
  final logs = [
    WorkoutLog.fromJson({'id': '1', 'exercise_id': '0001', 'reps': 10, 'sets': 3, 'duration_sec': 120, 'completed_at': now}),
    WorkoutLog.fromJson({'id': '2', 'exercise_id': '9', 'reps': 5, 'sets': 2, 'duration_sec': 0, 'completed_at': now}),
  ];

  for (final (n, t) in [('sáng', lightTheme), ('tối', darkTheme)]) {
    testWidgets('hiện số liệu và tên bài ($n)', (tester) async {
      await tester.pumpWidget(MaterialApp(
          theme: t,
          home: DashboardScreen(
            loadLogs: () async => logs,
            loadNames: () async => {'0001': 'Gập bụng'},
            loadA2ui: () async => [],
          )));
      await tester.pumpAndSettle();
      expect(find.text('Gập bụng'), findsOneWidget);
      expect(find.text('Bài tập 9'), findsOneWidget);
      expect(find.text('40'), findsOneWidget); // 30 + 10 rep
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('lỗi backend có nút thử lại', (tester) async {
    var calls = 0;
    await tester.pumpWidget(MaterialApp(
        theme: darkTheme,
        home: DashboardScreen(
          loadLogs: () async => calls++ == 0 ? throw Exception('x') : <WorkoutLog>[],
          loadNames: () async => {},
          loadA2ui: () async => [],
        )));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chưa có hoạt động'), findsOneWidget);
  });
}
