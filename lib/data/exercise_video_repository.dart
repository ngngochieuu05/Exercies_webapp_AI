import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'exercise.dart';
import 'exercise_video_vi.dart';

/// CC0 videos and metadata: https://github.com/namnq/workout-free-videos
/// Pin the release so a later upstream edit cannot silently change the clips.
class ExerciseVideo {
  const ExerciseVideo({
    required this.id,
    required this.name,
    required this.primaryMuscle,
    required this.equipment,
    required this.level,
    required this.cues,
    required this.path,
    this.sourceUrl,
  });

  final String id, name, primaryMuscle, level, path;
  final List<String> equipment, cues;
  final String? sourceUrl;
  bool get requiresYMoveCredit => sourceUrl != null;

  String nameFor(String languageCode) =>
      languageCode == 'vi' ? exerciseVideosVi[id]?.name ?? name : name;
  String muscleFor(String languageCode) => languageCode == 'vi'
      ? videoMusclesVi[primaryMuscle] ?? primaryMuscle
      : primaryMuscle;
  List<String> equipmentFor(String languageCode) => languageCode == 'vi'
      ? [for (final item in equipment) videoEquipmentVi[item] ?? item]
      : equipment;
  String levelFor(String languageCode) =>
      languageCode == 'vi' ? videoLevelsVi[level] ?? level : level;
  List<String> cuesFor(String languageCode) =>
      languageCode == 'vi' ? exerciseVideosVi[id]?.cues ?? cues : cues;

  Uri get url => Uri.parse(sourceUrl ??
    'https://cdn.jsdelivr.net/gh/namnq/workout-free-videos@v2.0.0/$path');

  factory ExerciseVideo.fromJson(Map<String, dynamic> json) {
    final path = (json['video'] as Map<String, dynamic>)['path'] as String;
    if (!path.startsWith('media/video/') || !path.endsWith('.mp4') || path.contains('..')) {
      throw const FormatException('Invalid exercise video path');
    }
    return ExerciseVideo(
      id: json['id'] as String,
      name: json['name'] as String,
      primaryMuscle: json['primaryMuscle'] as String,
      equipment: (json['equipment'] as List).cast<String>(),
      level: json['level'] as String,
      cues: (json['cues'] as List).cast<String>(),
      path: path,
    );
  }
}

class ExerciseVideoRepository {
  ExerciseVideoRepository({Future<String> Function()? catalogLoader})
      : _catalogLoader = catalogLoader ?? (() => rootBundle.loadString('assets/data/exercise_videos.json'));

  static final instance = ExerciseVideoRepository();

  final Future<String> Function() _catalogLoader;
  Future<List<ExerciseVideo>>? _cache;

  Future<List<ExerciseVideo>> all() => _cache ??= _fetch().catchError((Object error) {
    _cache = null;
    throw error;
  });

  Future<List<ExerciseVideo>> _fetch() async {
    final rows = jsonDecode(await _catalogLoader()) as List;
    final videos = [
      for (final row in rows) ExerciseVideo.fromJson(row as Map<String, dynamic>),
    ];
    if (videos.length != 57) throw const FormatException('Expected 57 exercise videos');
    return [...videos, ..._ymoveVideos.values];
  }

  /// Explicit IDs were reviewed against the existing exercise catalog.
  /// Other exercises are matched only when the English names are identical.
  static const _videoByExerciseId = <String, String>{
    '0289': 'c01', '0047': 'c02', '1293': 'c03', '0251': 'c04',
    '0334': 's02', '0030': 't01', '1755': 't03', '0318': 'b02',
    '0451': 'f02', '0095': 'r01', '0406': 'r02', '0120': 'r03',
    '0861': 'u01', '0027': 'u03', '2330': 'l01', '1429': 'l02',
    '0238': 'l03', '0573': 'g02', '0044': 'g03', '1461': 'q01',
    '0743': 'q03', '0599': 'h02', '1391': 'v03', '0598': 'd01',
    '0031': 'b01', '0126': 'f01', '0832': 'a03',
    '0739': 'q02', '0605': 'v01', '0594': 'v02',
  };

  // Free commercial-use clips: https://ymove.app/free-exercise-videos
  // The four movements and equipment were checked against assets/data/exercises.json.
  static const _ymoveVideos = <String, ExerciseVideo>{
    '0025': ExerciseVideo(id: 'ym-bench-press', name: 'Barbell Bench Press',
      primaryMuscle: 'chest', equipment: ['barbell', 'bench'], level: 'beginner',
      cues: ['Keep your shoulder blades against the bench.', 'Lower the bar under control.', 'Press upward without bouncing.'],
      path: '', sourceUrl: 'https://ymove.app/mkt/tim-barbell-bench-press.mp4'),
    '0032': ExerciseVideo(id: 'ym-deadlift', name: 'Barbell Deadlift',
      primaryMuscle: 'hamstrings', equipment: ['barbell'], level: 'intermediate',
      cues: ['Keep the bar close to your legs.', 'Brace your trunk before lifting.', 'Stand tall without leaning back.'],
      path: '', sourceUrl: 'https://ymove.app/mkt/tim-barbell-deadlift.mp4'),
    '0549': ExerciseVideo(id: 'ym-kettlebell-swing', name: 'Kettlebell Swing',
      primaryMuscle: 'glutes', equipment: ['kettlebell'], level: 'intermediate',
      cues: ['Hinge at your hips.', 'Drive the kettlebell forward with your hips.', 'Let the bell swing back with control.'],
      path: '', sourceUrl: 'https://ymove.app/mkt/tim-kettlebell-swing.mp4'),
    '0313': ExerciseVideo(id: 'ym-hammer-curl', name: 'Hammer Curls',
      primaryMuscle: 'biceps', equipment: ['dumbbell'], level: 'beginner',
      cues: ['Keep your palms facing inward.', 'Hold your elbows near your sides.', 'Lower the dumbbells slowly.'],
      path: '', sourceUrl: 'https://ymove.app/mkt/tim-hammer-curls.mp4'),
  };

  /// True only for exercises explicitly checked against an available MP4.
  static bool hasVideoFor(Exercise exercise) =>
      _videoByExerciseId.containsKey(exercise.id) || _ymoveVideos.containsKey(exercise.id);

  static String _normalized(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  Future<ExerciseVideo?> forExercise(Exercise exercise) async {
    final ymoveVideo = _ymoveVideos[exercise.id];
    if (ymoveVideo != null) return ymoveVideo;
    final videos = await all();
    final sourceId = _videoByExerciseId[exercise.id];
    if (sourceId != null) {
      for (final video in videos) {
        if (video.id == sourceId) return video;
      }
    }
    final name = _normalized(exercise.name);
    for (final video in videos) {
      if (_normalized(video.name) == name) return video;
    }
    return null;
  }
}
