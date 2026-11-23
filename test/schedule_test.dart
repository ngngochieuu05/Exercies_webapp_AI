import 'package:exercies_app_vlm/core/theme.dart';
import 'package:exercies_app_vlm/data/exercise.dart';
import 'package:exercies_app_vlm/features/schedule/add_schedule_screen.dart';
import 'package:exercies_app_vlm/features/schedule/schedule_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _ex = Exercise.fromJson({'id': '1', 'name': 'push-up', 'name_vi': 'Hít đất', 'muscle_group': 'pecs'});

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Exercise ưu tiên tiếng Việt, rơi về tiếng Anh', () {
    expect(_ex.displayName, 'Hít đất');
    expect(_ex.displayMuscleGroup, 'pecs');
  });

  test('repository: thêm, lọc theo ngày, hoàn thành, xóa', () async {
    final r = ScheduleRepository();
    final d = DateTime(2026, 5, 1, 9);
    await r.add(ScheduleItem(id: 'a', exerciseId: '1', exerciseName: 'A', at: d.add(const Duration(hours: 2))));
    await r.add(ScheduleItem(id: 'b', exerciseId: '2', exerciseName: 'B', at: d));
    await r.add(ScheduleItem(id: 'c', exerciseId: '3', exerciseName: 'C', at: d.add(const Duration(days: 1))));
    expect([for (final i in await r.forDay(d)) i.id], ['b', 'a']);
    await r.toggleDone('a');
    expect((await r.all()).firstWhere((i) => i.id == 'a').done, isTrue);
    await r.remove('a');
    expect((await r.all()).length, 2);
  });

  test('repository chịu được dữ liệu hỏng', () async {
    SharedPreferences.setMockInitialValues({'schedule_items': 'khong phai json'});
    expect(await ScheduleRepository().all(), isEmpty);
  });

  testWidgets('form: chọn sẵn bài, lưu vào repository', (tester) async {
    final repo = ScheduleRepository();
    await tester.pumpWidget(MaterialApp(
        theme: darkTheme,
        home: Builder(
            builder: (c) => TextButton(
                onPressed: () => Navigator.push(
                    c, MaterialPageRoute(builder: (_) => AddScheduleScreen(exercise: _ex, repository: repo))),
                child: const Text('mở')))));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    expect(find.text('Hít đất'), findsOneWidget);
    await tester.tap(find.byTooltip('Tăng Số hiệp'));
    await tester.pump();
    await tester.tap(find.text('Lưu lịch'));
    await tester.pumpAndSettle();
    final saved = (await tester.runAsync(repo.all))!;
    expect(saved.single.exerciseName, 'Hít đất');
    expect(saved.single.sets, 4);
  });
}
