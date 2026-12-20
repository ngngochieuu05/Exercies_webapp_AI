import 'dart:convert';
import 'dart:io';

import 'package:exercies_app_vlm/data/food_repository.dart';
import 'package:exercies_app_vlm/kit/common_widget/food_photo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final foods = (jsonDecode(
    File('assets/data/foods_usda_provenance.json').readAsStringSync(),
  ) as List).map((row) => Food.fromJson(Map<String, dynamic>.from(row))).toList();

  test('all catalog foods have bundled JPEG photos for offline display', () {
    expect(foods.length, 10);
    for (final food in foods) {
      final photoFile = File('assets/data/food_photo_${food.id}.b64');
      expect(photoFile.existsSync(), isTrue, reason: '${food.id}');
      final bytes = base64Decode(photoFile.readAsStringSync().trim());
      expect(bytes.length, greaterThan(1024), reason: '${food.id}');
      expect(bytes.take(3), [0xff, 0xd8, 0xff], reason: '${food.id}');
    }
  });

  testWidgets('catalog food image is clipped to a circle',
      (tester) async {
    final food = foods.singleWhere((food) => food.id == 173944);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: FoodPhoto(food: food, width: 100, height: 100)),
    ));
    await tester.pump();
    expect(find.byType(ClipOval), findsOneWidget);
  });
}
