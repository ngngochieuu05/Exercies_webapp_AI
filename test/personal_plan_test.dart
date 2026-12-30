import 'package:exercies_app_vlm/models/exercise.dart';
import 'package:exercies_app_vlm/models/personal_plan.dart';
import 'package:exercies_app_vlm/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('weekly plan respects chosen days and available equipment', () {
    final catalog = <Exercise>[
      for (final group in ['chest', 'back', 'shoulders', 'upper arms', 'upper legs', 'lower legs', 'waist'])
        for (var i = 0; i < 6; i++)
          Exercise.fromJson({
            'id': '$group-$i',
            'name': '$group $i',
            'body_part': group,
            'equipment': i == 0 ? 'dumbbell' : 'body weight',
          }),
    ];
    const profile = UserProfile(goal: 'build_muscle', heightCm: 170, weightKg: 70, birthYear: 2000);
    const preferences = PlanPreferences(weekdays: [1, 3, 5, 7], equipment: 'body_weight');
    final plan = PersonalPlanGenerator.generate(profile, preferences, catalog);

    expect(plan.workouts.map((w) => w.weekday), [1, 3, 5, 7]);
    expect(plan.workouts.map((w) => w.focus), ['upper', 'lower', 'upper', 'lower']);
    expect(plan.workouts.every((w) => w.exercises.length == 4), isTrue);
    expect(plan.workouts.expand((w) => w.exercises).every((e) => e.equipment == 'body weight'), isTrue);
    expect(plan.workouts.expand((w) => w.exercises).map((e) => e.id).toSet().length, 16);
  });

  test('breakfast idea changes with the profile goal', () {
    final regular = PersonalPlanGenerator.generate(const UserProfile(goal: 'stay_fit'), const PlanPreferences(), []);
    final muscle = PersonalPlanGenerator.generate(const UserProfile(goal: 'build_muscle'), const PlanPreferences(), []);
    expect(regular.meals.first.en, isNot(muscle.meals.first.en));
  });

  test('meal ideas avoid selected allergens and vegetarian exclusions', () {
    const p = PlanPreferences(diet: 'vegetarian', allergies: {'egg', 'milk', 'fish'});
    final plan = PersonalPlanGenerator.generate(const UserProfile(), p, []);
    expect(plan.meals, hasLength(3));
    expect(plan.meals.every((m) => m.vegetarian && m.allergens.intersection(p.allergies).isEmpty), isTrue);
    expect(p.bedtimeMinutes, 23 * 60);
    expect(PlanPreferences.fromJson(p.toJson()).allergies, p.allergies);
  });

  test('plan setup is stored separately for each user', () async {
    SharedPreferences.setMockInitialValues({});
    await PersonalPlanStore.load('user-a');
    expect(PersonalPlanStore.setupDone, isFalse);
    await PersonalPlanStore.save('user-a', const PlanPreferences(weekdays: [2, 4]));
    await PersonalPlanStore.load('user-b');
    expect(PersonalPlanStore.current, isNull);
    expect(PersonalPlanStore.setupDone, isFalse);
    await PersonalPlanStore.skip('user-b');
    await PersonalPlanStore.load('user-a');
    expect(PersonalPlanStore.current?.weekdays, [2, 4]);
    await PersonalPlanStore.load('user-b');
    expect(PersonalPlanStore.setupDone, isTrue);
    expect(PersonalPlanStore.current, isNull);
  });
}
