import 'package:exercies_app_vlm/models/exercise.dart';
import 'package:exercies_app_vlm/features/schedule/schedule_repository.dart';
import 'package:exercies_app_vlm/views/workout_tracker/add_schedule_view.dart';
import 'package:exercies_app_vlm/views/workout_tracker/workout_schedule_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

Future<List<Exercise>> _fake() async => [
      Exercise.fromJson({'id': '1', 'name': 'push-up', 'name_vi': 'Hít đất'}),
      Exercise.fromJson({'id': '2', 'name': 'squat', 'name_vi': 'Gánh đùi'}),
    ];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('AddScheduleView: chặn lưu khi chưa chọn, rồi chọn và lưu', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(home: AddScheduleView(date: DateTime(2026, 5, 1), exercisesLoader: _fake)));
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(find.text('Hãy chọn bài tập trước'), findsOneWidget);
    expect(await ScheduleRepository().all(), isEmpty);

    await tester.tap(find.text('Chưa chọn'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'gánh');
    await tester.pumpAndSettle();
    expect(find.text('Hít đất'), findsNothing);
    await tester.tap(find.text('Gánh đùi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    final all = await ScheduleRepository().all();
    expect(all.single.exerciseName, 'Gánh đùi');
    expect(all.single.at.day, 1);
  });

  testWidgets('WorkoutScheduleView: thấy lịch, đánh dấu xong, xóa', (tester) async {
    final now = DateTime.now();
    await ScheduleRepository().add(ScheduleItem(
        id: 'x', exerciseId: '1', exerciseName: 'Hít đất', at: DateTime(now.year, now.month, now.day, 8, 30), difficulty: 'hard'));
    await tester.pumpWidget(testApp(home: const WorkoutScheduleView()));
    await tester.pumpAndSettle();
    expect(find.text('Hít đất'), findsOneWidget);
    expect(find.textContaining('Khó'), findsOneWidget);

    await tester.tap(find.text('Hít đất'));
    await tester.pumpAndSettle();
    expect((await ScheduleRepository().all()).single.done, isTrue);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa').last);
    await tester.pumpAndSettle();
    expect(await ScheduleRepository().all(), isEmpty);
    expect(find.text('Ngày này chưa có lịch tập'), findsOneWidget);
  });
}
