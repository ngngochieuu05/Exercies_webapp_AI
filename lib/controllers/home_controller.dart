import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/activity_store.dart';
import '../models/api_service.dart';
import '../models/home_repository.dart';
import '../models/personal_plan.dart';
import '../models/session.dart';
import '../models/user_profile.dart';
import '../models/workout_log.dart';

export '../models/home_repository.dart' show HomeDaily;
export '../models/workout_log.dart' show WorkoutLog;

/// Owns the state and logic of the Home page (loading, saving, guest handling).
class HomeController extends ChangeNotifier {
  HomeController({this.loadLogs, this.loadNames, this.loadDaily}) {
    ProfileStore.profile.addListener(_onExternalChange);
    SleepStore.entries.addListener(_onExternalChange);
    ApiService.workoutsChanged.addListener(refreshWorkouts);
  }

  final Future<List<WorkoutLog>> Function()? loadLogs;
  final Future<Map<String, String>> Function()? loadNames;
  final Future<HomeDaily> Function()? loadDaily;

  static const demoSleepWeek = [420, 450, 435, 465, 440, 455, 445];

  List<WorkoutLog> _logs = [];
  Map<String, String> _exerciseNames = {};
  HomeDaily _daily = const HomeDaily();
  List<HomeDaily?> _history = List.filled(7, null);
  bool _loading = true, _failed = false, _dailyFailed = false;
  bool _showDemoMetrics = false;
  DateTime _day = DateTime.now();
  bool _disposed = false;

  List<WorkoutLog> get logs => _logs;
  Map<String, String> get exerciseNames => _exerciseNames;
  HomeDaily get daily => _daily;
  List<HomeDaily?> get history => _history;
  bool get loading => _loading;
  bool get failed => _failed;
  bool get dailyFailed => _dailyFailed;
  bool get showDemoMetrics => _showDemoMetrics;
  DateTime get day => _day;
  bool get isGuest => Session.isGuest;
  String? get currentUserId => Session.userId;
  UserProfile get profile => ProfileStore.profile.value;
  PlanPreferences? get plan => PersonalPlanStore.current;
  List<int?> get sleepWeek => SleepStore.lastWeek(SleepStore.entries.value, _day);
  List<int> get reps => dailyReps(_logs, _day);

  /// Metrics shown on the cards (sample values when the preview is on).
  HomeDaily get displayDaily => _showDemoMetrics
      ? HomeDaily(
          waterMl: 1800,
          sleepMinutes: demoSleepWeek.last,
          caloriesBurned: 320,
          waterTargetMl: _daily.waterTargetMl,
          workoutTargetMinutes: _daily.workoutTargetMinutes,
        )
      : _daily;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _onExternalChange() => _notify();

  /// Re-render after state owned elsewhere (e.g. the personal plan) changed.
  void refresh() => _notify();

  void toggleDemoMetrics() {
    _showDemoMetrics = !_showDemoMetrics;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    ProfileStore.profile.removeListener(_onExternalChange);
    SleepStore.entries.removeListener(_onExternalChange);
    ApiService.workoutsChanged.removeListener(refreshWorkouts);
    super.dispose();
  }

  Future<void> load() async {
    final uid = Session.userId;
    final day = DateTime.now();
    _loading = true;
    _failed = false;
    _dailyFailed = false;
    _notify();
    var failed = false, dailyFailed = false;
    List<WorkoutLog> logs = [];
    Map<String, String> names = {};
    HomeDaily daily = const HomeDaily();
    await Future.wait([
      if (loadLogs == null)
        SleepStore.load().catchError((Object _) {
          failed = true;
        }),
      () async {
        try {
          logs = newestFirst(await (loadLogs ?? ApiService.getWorkouts)());
        } catch (_) {
          failed = true;
        }
      }(),
      () async {
        try {
          names = await (loadNames ?? loadExerciseNames)();
        } catch (_) {
          // IDs remain available when the catalog cannot be read.
        }
      }(),
      () async {
        try {
          daily = await (loadDaily?.call() ?? HomeRepository.load(day));
        } catch (_) {
          failed = dailyFailed = true;
        }
      }(),
      if (loadLogs == null && uid != null) ProfileStore.load(uid),
    ]);
    if (_disposed || Session.userId != uid) return;
    _logs = logs;
    _exerciseNames = names;
    _daily = daily;
    _day = day;
    _history[6] = daily;
    _loading = false;
    _failed = failed;
    _dailyFailed = dailyFailed;
    _notify();
    unawaited(_loadHistory(day, uid));
  }

  Future<void> refreshWorkouts() async {
    try {
      final logs = newestFirst(await (loadLogs ?? ApiService.getWorkouts)());
      if (_disposed) return;
      _logs = logs;
      _notify();
    } catch (_) {
      // Keep the last chart values while the backend is unavailable.
    }
  }

  Future<void> _loadHistory(DateTime day, String? uid) async {
    if (loadDaily != null) return;
    final history = await Future.wait<HomeDaily?>([
      for (var i = 6; i > 0; i--)
        () async {
          try {
            return await HomeRepository.load(DateTime(day.year, day.month, day.day - i));
          } catch (_) {
            return null;
          }
        }(),
    ]);
    if (_disposed || Session.userId != uid || !dayOf(_day).isAtSameMomentAs(dayOf(day))) return;
    _history = [...history, _daily];
    _notify();
  }

  /// Existing values for [day]; throws when they cannot be loaded.
  Future<HomeDaily> dailyFor(DateTime day) async =>
      day == dayOf(_day) ? _daily : await HomeRepository.load(day);

  /// Persists [data] for [day]. Throws on failure; returns false when the
  /// result no longer applies (disposed or account switched).
  Future<bool> saveDaily(DateTime day, HomeDaily data, {required String? uid}) async {
    if (Session.userId != uid) throw StateError('Account changed');
    await HomeRepository.save(day, data);
    if (_disposed || Session.userId != uid) return false;
    if (day == dayOf(_day)) _daily = data;
    final index = day.difference(dayOf(_day)).inDays + 6;
    if (index >= 0 && index < _history.length) _history[index] = data;
    _notify();
    return true;
  }
}
