import 'package:exercies_app_vlm/models/progress_photo_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ProgressPhoto json round trip and BMI', () {
    final p = ProgressPhoto(
      id: ProgressPhotoStore.newId(),
      takenAt: DateTime(2026, 5, 1, 8),
      angle: 'left',
      weightKg: 70,
      heightCm: 175,
      bodyFatPct: 18.5,
    );
    final q = ProgressPhoto.fromJson(p.toLocalJson());
    expect(q.id, p.id);
    expect(q.angle, 'left');
    expect(q.takenAt, p.takenAt);
    expect(q.bodyFatPct, 18.5);
    expect(q.bmi, closeTo(22.86, 0.01));
  });

  test('invalid angle falls back and missing metrics give null BMI', () {
    final p = ProgressPhoto.fromJson({'id': 'x', 'taken_at': '2026-01-01T00:00:00Z', 'angle': 'bogus'});
    expect(p.angle, 'front');
    expect(p.bmi, isNull);
    expect(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$').hasMatch(ProgressPhotoStore.newId()), isTrue);
  });
}
