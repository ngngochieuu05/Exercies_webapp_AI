import 'package:exercies_app_vlm/controllers/meal_controller.dart';
import 'package:exercies_app_vlm/models/activity_store.dart';
import 'package:exercies_app_vlm/models/food_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const food = Food(id: 1, nameVi: 'Ức gà', nameEn: 'Chicken', image: 'a.png', sourceUrl: 'u',
      kcal: 165, protein: 31, fat: 3.6, carbs: 0);

  test('grams validation and portion scaling', () {
    expect(MealController.validGrams(MealController.parseGrams('150,5')), isTrue);
    expect(MealController.validGrams(MealController.parseGrams('0')), isFalse);
    expect(MealController.validGrams(MealController.parseGrams('5001')), isFalse);
    expect(MealController.validGrams(MealController.parseGrams('abc')), isFalse);
    expect(MealController.portion(food, true, '200')['kcal_n'], 330);
    expect(MealController.portion(food, true, 'x')['kcal_n'], 165);
  });

  test('catalog filter and slot filter', () {
    FoodRepository.foods.value = [food];
    final c = MealController();
    addTearDown(c.dispose);
    expect(c.filteredCatalog(true, category: 1), hasLength(1));
    expect(c.filteredCatalog(true, category: 2), isEmpty);
    expect(c.filteredCatalog(true, query: 'gà'), hasLength(1));
    expect(c.foodCount, 1);
    c.setSlot('');
    expect(c.slot, isNull);
    c.setDays(null);
    expect(c.days, 7);
    expect(c.chartPercents(), hasLength(7));
    expect(MealController.hhmm(DateTime(2026, 1, 1, 7, 5)), '07:05');
    MealStore.meals.value = [];
  });
}
