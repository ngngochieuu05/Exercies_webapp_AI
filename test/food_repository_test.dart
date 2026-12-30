import 'dart:convert';
import 'dart:io';
import 'package:exercies_app_vlm/models/food_repository.dart';
import 'package:exercies_app_vlm/models/activity_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('USDA pilot has ten traceable foods and scales prepared portions', () {
    final rows = jsonDecode(File('assets/data/foods_usda_provenance.json').readAsStringSync()) as List;
    final foods = rows.map((j) => Food.fromJson(Map<String, dynamic>.from(j))).toList();
    expect(foods.length, 10);
    expect(foods.map((f) => f.id).toSet().length, 10);
    for (final f in foods) {
      expect(f.nameVi, isNot(contains('?')));
      expect(f.sourceUrl, contains('/${f.id}/'));
      expect(File(f.image).existsSync(), isTrue);
    }
    final chicken = foods.singleWhere((f) => f.id == 171477);
    final p = chicken.portion(true, 150);
    expect(p['kcal_n'], 248);
    expect(p['protein'], 47);
    expect(() => chicken.portion(true, double.nan), throwsArgumentError);
    expect(() => chicken.portion(true, 0), throwsArgumentError);
    final entry = MealEntry(id: '1', name: chicken.nameVi, image: chicken.image,
      slot: 'lunch', at: DateTime(2026, 11, 28, 12), foodId: chicken.id, grams: 150);
    final restored = MealEntry.fromJson(entry.toJson()).copyWith(remind: true);
    expect(restored.foodId, chicken.id);
    expect(restored.grams, 150);
  });
}
