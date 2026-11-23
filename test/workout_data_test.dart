import 'package:exercies_app_vlm/data/exercise.dart';
import 'package:exercies_app_vlm/data/exercise_repository.dart';
import 'package:exercies_app_vlm/data/workout_program.dart';
import 'package:exercies_app_vlm/kit/view/workout_tracker/exercises_stpe_details.dart';
import 'package:exercies_app_vlm/kit/view/workout_tracker/workout_tracker_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

const _parts = ['chest', 'back', 'shoulders', 'upper arms', 'lower arms', 'upper legs', 'lower legs', 'waist', 'cardio'];

List<Exercise> _fake() => [
      for (var i = 0; i < 90; i++)
        Exercise.fromJson({
          'id': '$i',
          'name': 'Move $i',
          'name_vi': 'Bài $i',
          'body_part': _parts[i % _parts.length],
          'equipment': (i ~/ 9) % 3 == 0 ? 'dumbbell' : 'body weight',
          'target': 'abs',
          'instructions': {'en': 'Do it. Then rest.', 'vi': 'Làm đi. Rồi nghỉ.'},
        }),
    ];

ExerciseRepository _repo() => ExerciseRepository(loader: () async => _fake(), poseIds: () async => {'5'});

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('chương trình: đủ 4, không rỗng, ưu tiên bài body weight/pose', () async {
    final ps = await _repo().programs();
    expect(ps.map((p) => p.kind), ProgramKind.values);
    for (final p in ps) {
      expect(p.exercises.length, inInclusiveRange(8, 14));
      expect(p.minutes, greaterThan(0));
    }
    final abs = ps.firstWhere((p) => p.kind == ProgramKind.abs);
    expect(abs.exercises.every((e) => e.bodyPart == 'waist'), isTrue);
    final lower = ps.firstWhere((p) => p.kind == ProgramKind.lower);
    expect(lower.exercises.first.id, '5'); // bài có luật pose (upper legs) đứng đầu
    final bw = lower.exercises.where((e) => e.equipment == 'body weight').length;
    expect(bw, greaterThan(lower.exercises.length - bw));
  });

  test('repository: tra id, lọc, tìm vi/en', () async {
    final r = _repo();
    expect((await r.byId('5'))?.name, 'Move 5');
    expect(await r.byId('zzz'), isNull);
    expect((await r.search(bodyPart: 'waist')).every((e) => e.bodyPart == 'waist'), isTrue);
    expect((await r.search(equipment: 'dumbbell')).length, 36);
    expect((await r.search(query: 'move 7')).length, 11); // 7, 70..79
    expect((await r.search(query: 'Bài 7')).length, 11);
    expect(await r.search(query: 'khongco'), isEmpty);
  });

  testWidgets('WorkoutTrackerView hiện chương trình rồi mở chi tiết', (tester) async {
    ExerciseRepository.instance = _repo();
    await tester.pumpWidget(testApp(home: const WorkoutTrackerView(), lang: 'en'));
    await tester.pumpAndSettle();
    final first = find.text('Fullbody Workout').last;
    await tester.scrollUntilVisible(first, 200, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('12 Exercises'), findsWidgets);
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.text("You'll Need"), findsOneWidget);
    expect(find.textContaining('12 exercises'), findsOneWidget);
  });

  testWidgets('ExercisesStepDetails hiện tên và bước', (tester) async {
    final e = _fake()[1];
    await tester.pumpWidget(testApp(home: ExercisesStepDetails(exercise: e), lang: 'vi'));
    await tester.pump();
    expect(find.text('Bài 1'), findsOneWidget);
    expect(find.text('Làm đi.'), findsOneWidget);
    expect(find.text('Rồi nghỉ.'), findsOneWidget);
    expect(find.text('Kiểm tra động tác bằng camera'), findsNothing);
  });
}
