import 'package:material_ui/material_ui.dart';
import 'package:exercies_app_vlm/data/notification_item.dart';
import 'package:exercies_app_vlm/data/workout_log.dart';
import 'package:exercies_app_vlm/kit/view/home/activity_tracker_view.dart';
import 'package:exercies_app_vlm/kit/view/home/finished_workout_view.dart';
import 'package:exercies_app_vlm/kit/view/home/home_view.dart';
import 'package:exercies_app_vlm/kit/view/home/notification_view.dart';
import 'package:exercies_app_vlm/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

WorkoutLog log(String id, DateTime t, {int reps = 10, int sets = 3}) => WorkoutLog.fromJson(
    {'id': id, 'exercise_id': 'e1', 'reps': reps, 'sets': sets, 'duration_sec': 125, 'completed_at': t.toUtc().toIso8601String()});

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final now = DateTime(2026, 11, 23, 12);
  final logs = [log('a', now.subtract(const Duration(minutes: 5))), log('b', now.subtract(const Duration(days: 2)), reps: 5, sets: 2)];
  Future<List<WorkoutLog>> loadLogs() async => logs;
  Future<Map<String, String>> loadNames() async => {'e1': 'Squat'};

  test('dailyReps gom theo ngày, bỏ ngoài 7 ngày', () {
    final r = dailyReps([...logs, log('c', now.subtract(const Duration(days: 9)))], now);
    expect(r, [0, 0, 0, 0, 10, 0, 30]);
  });

  test('newestFirst sắp mới trước', () => expect(newestFirst(logs.reversed.toList()).first.id, 'a'));

  test('agoText', () {
    final l = AppLocalizationsEn();
    expect(agoText(l, now, now), 'Just now');
    expect(agoText(l, now.subtract(const Duration(minutes: 1)), now), '1 minute ago');
    expect(agoText(l, now.subtract(const Duration(hours: 3)), now), '3 hours ago');
    expect(agoText(l, now.subtract(const Duration(days: 2)), now), '2 days ago');
  });

  testWidgets('Home hiện tên bài từ log; lỗi mạng -> trạng thái trống', (t) async {
    await t.pumpWidget(testApp(home: HomeView(loadLogs: loadLogs, loadNames: loadNames), lang: 'en'));
    await t.pump();
    await t.scrollUntilVisible(find.text('Squat').first, 300, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('3 sets x 10 reps'), findsWidgets);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(testApp(home: HomeView(loadLogs: () async => throw Exception('x'), loadNames: loadNames), lang: 'en'));
    await t.pump();
    await t.scrollUntilVisible(find.text('No workouts yet'), 300, scrollable: find.byType(Scrollable).first);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('Activity dựng biểu đồ + latest từ log', (t) async {
    await t.pumpWidget(testApp(home: ActivityTrackerView(loadLogs: loadLogs, loadNames: loadNames), lang: 'en'));
    await t.pump();
    await t.scrollUntilVisible(find.textContaining('Squat').first, 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Squat - 3 sets x 10 reps'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('FinishedWorkout: log mới nhất, và trạng thái trống', (t) async {
    await t.pumpWidget(testApp(home: FinishedWorkoutView(loadLogs: loadLogs, loadNames: loadNames), lang: 'en'));
    await t.pump();
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('2 min 5 s'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(testApp(home: FinishedWorkoutView(loadLogs: () async => [], loadNames: loadNames), lang: 'en'));
    await t.pump();
    expect(find.text('No workouts yet'), findsOneWidget);
  });

  testWidgets('Notification: có dữ liệu / lỗi 404 -> trống', (t) async {
    await t.pumpWidget(testApp(
        home: NotificationView(loadItems: () async => [NotificationItem.fromJson({'id': 1, 'title': 'Xin chào', 'sent_at': '2026-11-23T01:00:00Z'})]),
        lang: 'en'));
    await t.pump();
    expect(find.text('Xin chào'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(testApp(home: NotificationView(loadItems: () async => throw Exception('HTTP 404')), lang: 'en'));
    await t.pump();
    expect(find.text('No notifications yet'), findsOneWidget);
  });
}
