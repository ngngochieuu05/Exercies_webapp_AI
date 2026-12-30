import 'package:exercies_app_vlm/controllers/progress_photo_controller.dart';
import 'package:exercies_app_vlm/models/progress_photo_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ProgressPhoto ph(String id, DateTime t, {double? w}) => ProgressPhoto(id: id, takenAt: t, weightKg: w);

  test('groupByDay groups by date, newest first', () {
    final g = ProgressPhotoController.groupByDay([
      ph('a', DateTime(2026, 1, 1, 8)),
      ph('b', DateTime(2026, 1, 3, 9)),
      ph('c', DateTime(2026, 1, 1, 20)),
    ]);
    expect(g.length, 2);
    expect(g.first.key, DateTime(2026, 1, 3));
    expect(g.last.value.length, 2);
  });

  test('orderedPair puts older photo first and metric diff', () {
    final c = ProgressPhotoController();
    addTearDown(c.dispose);
    expect(c.orderedPair, isNull);
    final old = ph('o', DateTime(2026, 1, 1), w: 70), nw = ph('n', DateTime(2026, 2, 1), w: 68);
    c.selectFirst(nw);
    c.selectSecond(old);
    expect(c.canCompare, isTrue);
    expect(c.orderedPair!.$1.id, 'o');
    expect(ProgressPhotoController.weightDiff(old, nw).diff, -2);
    expect(ProgressPhotoController.heightDiff(old, nw).diff, isNull);
  });
}
