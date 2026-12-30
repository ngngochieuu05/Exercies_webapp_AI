import 'dart:convert';

import 'package:exercies_app_vlm/models/api_service.dart';
import 'package:exercies_app_vlm/models/exercise.dart';
import 'package:exercies_app_vlm/models/exercise_video_repository.dart';
import 'package:exercies_app_vlm/models/exercise_video_vi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final rows = [
    for (var i = 0; i < 57; i++)
      {
        'id': i == 0 ? 'c01' : 'source-$i',
        'name': i == 0 ? 'Dumbbell Bench Press' : 'Demo $i',
        'primaryMuscle': 'chest',
        'equipment': ['dumbbell', 'bench'],
        'level': 'beginner',
        'cues': ['Keep control'],
        'video': {'path': 'media/video/demo-$i.mp4'},
      },
  ];

  test('loads 57 CC0 and four licensed videos and links reviewed IDs', () async {
    final repo = ExerciseVideoRepository(catalogLoader: () async => jsonEncode(rows));
    final videos = await repo.all();
    expect(videos, hasLength(61));
    expect(videos.first.url.toString(),
        'https://cdn.jsdelivr.net/gh/namnq/workout-free-videos@v2.0.0/media/video/demo-0.mp4');
    expect((await repo.forExercise(Exercise.fromJson({
      'id': '0289', 'name': 'some translated title',
    })))?.id, 'c01');
    final licensed = await repo.forExercise(Exercise.fromJson({
      'id': '0025', 'name': 'barbell bench press',
    }));
    expect(licensed?.url.toString(), 'https://ymove.app/mkt/tim-barbell-bench-press.mp4');
    expect(licensed?.requiresYMoveCredit, isTrue);
    expect(ExerciseVideoRepository.hasVideoFor(Exercise.fromJson({'id': '0025'})), isTrue);
    expect(ExerciseVideoRepository.hasVideoFor(Exercise.fromJson({'id': '9999'})), isFalse);
    expect(licensed?.nameFor('vi'), 'Đẩy tạ đòn trên ghế phẳng');
    expect(await repo.forExercise(Exercise.fromJson({
      'id': '9999', 'name': 'unrelated exercise',
    })), isNull);
  });

  test('all source videos have Vietnamese names and instructions', () async {
    const sourceIds = [
      'ym-bench-press', 'ym-deadlift', 'ym-kettlebell-swing', 'ym-hammer-curl',
      'c01', 'c02', 'c03', 'c04', 's01', 's02', 's03',
      't01', 't02', 't03', 'b01', 'b02', 'b03',
      'f01', 'f02', 'f03', 'r01', 'r02', 'r03',
      'u01', 'u02', 'u03', 'l01', 'l02', 'l03',
      'k01', 'a01', 'a02', 'a03', 'o01', 'o02', 'o03',
      'g01', 'g02', 'g03', 'q01', 'q02', 'q03', 'q04',
      'h01', 'h02', 'h03', 'h04', 'v01', 'v02', 'v03',
      'd01', 'd02', 'd03', 'e02', 'm01', 'm02', 'm03',
      'z01', 'z02', 'z03', 'z04',
    ];
    expect(exerciseVideosVi.keys.toSet(), sourceIds.toSet());
    for (final translation in exerciseVideosVi.values) {
      expect(translation.name, isNotEmpty);
      expect(translation.cues, hasLength(3));
      expect(translation.cues.every((cue) => cue.isNotEmpty), isTrue);
    }
    final video = ExerciseVideo.fromJson(rows.first);
    expect(video.nameFor('vi'), 'Đẩy tạ đơn trên ghế phẳng');
    expect(video.nameFor('en'), 'Dumbbell Bench Press');
    expect(video.muscleFor('vi'), 'ngực');
    expect(video.equipmentFor('vi'), ['tạ đơn', 'ghế tập']);
    expect(video.levelFor('vi'), 'cơ bản');
    expect(video.cuesFor('vi').first, contains('Đẩy tạ'));
    expect(video.cuesFor('en'), ['Keep control']);
  });

  test('exercise media ID resolves to its matching GIF', () {
    final exercise = Exercise.fromJson({
      'id': '0001',
      'name': '3/4 sit-up',
      'gif_url': null,
      'media_id': '2gPfomN',
    });
    expect(exercise.animationUrl?.toString(),
        'https://static.exercisedb.dev/media/2gPfomN.gif');
  });

  test('bundled catalog loads without HTTP', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final repo = ExerciseVideoRepository();
    final videos = await repo.all();
    expect(videos, hasLength(61));
    expect(videos.first.id, 'c01');
    expect(videos.last.id, 'ym-hammer-curl');
    final exercises = await ApiService.loadBundledExercises();
    expect(exercises, hasLength(1324));
    final matched = exercises.where(ExerciseVideoRepository.hasVideoFor).toList();
    expect(matched, hasLength(34));
    for (final exercise in matched) {
      expect(await repo.forExercise(exercise), isNotNull, reason: exercise.id);
    }
  });

  test('a failed catalog load can be retried', () async {
    var calls = 0;
    final repo = ExerciseVideoRepository(catalogLoader: () async {
      calls++;
      if (calls == 1) throw Exception('catalog unavailable');
      return jsonEncode(rows);
    });
    await expectLater(repo.all(), throwsException);
    expect(await repo.all(), hasLength(61));
    expect(calls, 2);
  });

  test('rejects an unsafe path from the catalog', () {
    expect(() => ExerciseVideo.fromJson({
      'id': 'x', 'name': 'X', 'primaryMuscle': 'chest',
      'equipment': ['bodyweight'], 'level': 'beginner', 'cues': ['cue'],
      'video': {'path': '../private.mp4'},
    }), throwsFormatException);
  });
}
