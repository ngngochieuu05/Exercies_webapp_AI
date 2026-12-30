import 'package:exercies_app_vlm/models/activity_store.dart';
import 'package:flutter_test/flutter_test.dart';
void main() {
 test('one-time alarm uses selected date and survives serialization', () {
  final date = DateTime(2026,12,4);
  final a = SleepAlarm(id: 'once', days: const [], onceDate: date);
  final b = SleepAlarm.fromJson(a.toJson());
  expect(b.appliesOn(date), isTrue);
  expect(b.appliesOn(date.add(const Duration(days:1))), isFalse);
  expect(b.nextBedtime(DateTime(2026,12,1)), DateTime(2026,12,4,22));
  expect(b.nextWake(DateTime(2026,12,1)), DateTime(2026,12,5,6));
 });
}
