import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'exercise.dart';
import 'user_profile.dart';

class PlanPreferences {
  final List<int> weekdays; // 1 = Monday, 7 = Sunday
  final int minutesPerSession;
  final String experience; // beginner | regular
  final String equipment; // body_weight | dumbbell | gym
  final String diet; // balanced | vegetarian
  final Set<String> allergies; // egg | milk | fish
  final int wakeMinutes;
  final int sleepHours;
  final bool needsProfessionalAdvice;

  const PlanPreferences({
    this.weekdays = const [1, 3, 5],
    this.minutesPerSession = 30,
    this.experience = 'beginner',
    this.equipment = 'body_weight',
    this.diet = 'balanced',
    this.allergies = const {},
    this.wakeMinutes = 7 * 60,
    this.sleepHours = 8,
    this.needsProfessionalAdvice = false,
  });

  PlanPreferences copyWith({
    List<int>? weekdays,
    int? minutesPerSession,
    String? experience,
    String? equipment,
    String? diet,
    Set<String>? allergies,
    int? wakeMinutes,
    int? sleepHours,
    bool? needsProfessionalAdvice,
  }) => PlanPreferences(
    weekdays: weekdays ?? this.weekdays,
    minutesPerSession: minutesPerSession ?? this.minutesPerSession,
    experience: experience ?? this.experience,
    equipment: equipment ?? this.equipment,
    diet: diet ?? this.diet,
    allergies: allergies ?? this.allergies,
    wakeMinutes: wakeMinutes ?? this.wakeMinutes,
    sleepHours: sleepHours ?? this.sleepHours,
    needsProfessionalAdvice: needsProfessionalAdvice ?? this.needsProfessionalAdvice,
  );

  Map<String, dynamic> toJson() => {
    'weekdays': weekdays,
    'minutes_per_session': minutesPerSession,
    'experience': experience,
    'equipment': equipment,
    'diet': diet,
    'allergies': allergies.toList(),
    'wake_minutes': wakeMinutes,
    'sleep_hours': sleepHours,
    'needs_professional_advice': needsProfessionalAdvice,
  };

  factory PlanPreferences.fromJson(Map<String, dynamic> j) {
    final days = ((j['weekdays'] as List?) ?? [1, 3, 5])
        .whereType<num>().map((n) => n.toInt()).where((n) => n >= 1 && n <= 7).toSet().toList()..sort();
    final minutes = (j['minutes_per_session'] as num?)?.toInt() ?? 30;
    final wake = (j['wake_minutes'] as num?)?.toInt() ?? 420;
    final hours = (j['sleep_hours'] as num?)?.toInt() ?? 8;
    return PlanPreferences(
      weekdays: days.length >= 2 && days.length <= 5 ? days : const [1, 3, 5],
      minutesPerSession: [20, 30, 45].contains(minutes) ? minutes : 30,
      experience: j['experience'] == 'regular' ? 'regular' : 'beginner',
      equipment: ['body_weight', 'dumbbell', 'gym'].contains(j['equipment']) ? j['equipment'] as String : 'body_weight',
      diet: j['diet'] == 'vegetarian' ? 'vegetarian' : 'balanced',
      allergies: ((j['allergies'] as List?) ?? []).whereType<String>().where((x) => {'egg', 'milk', 'fish'}.contains(x)).toSet(),
      wakeMinutes: wake >= 0 && wake < 1440 ? wake : 420,
      sleepHours: hours >= 7 && hours <= 10 ? hours : 8,
      needsProfessionalAdvice: j['needs_professional_advice'] == true,
    );
  }

  int get bedtimeMinutes => (wakeMinutes - sleepHours * 60) % 1440;
}

/// Kept per account on this device. A skipped setup can be reopened from Home.
class PersonalPlanStore {
  static PlanPreferences? current;
  static bool setupDone = false;
  static String? _uid;

  static String _key(String uid) => 'personal_plan:$uid';

  static Future<void> load(String? uid) async {
    _uid = uid;
    current = null;
    setupDone = false;
    if (uid == null) return;
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key(uid));
      if (raw == null) return;
      if (raw == 'skipped') {
        setupDone = true;
        return;
      }
      current = PlanPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      setupDone = true;
    } catch (_) {
      // Invalid local data is treated as an incomplete setup.
    }
  }

  static Future<void> save(String uid, PlanPreferences preferences) async {
    final ok = await (await SharedPreferences.getInstance()).setString(_key(uid), jsonEncode(preferences.toJson()));
    if (!ok) throw StateError('Could not save plan');
    if (_uid == uid) {
      current = preferences;
      setupDone = true;
    }
  }

  static Future<void> skip(String uid) async {
    final ok = await (await SharedPreferences.getInstance()).setString(_key(uid), 'skipped');
    if (!ok) throw StateError('Could not skip plan');
    if (_uid == uid) {
      current = null;
      setupDone = true;
    }
  }
}

class SuggestedMeal {
  final String vi, en;
  final Set<String> allergens;
  final bool vegetarian;
  const SuggestedMeal(this.vi, this.en, {this.allergens = const {}, this.vegetarian = true});

  String label(bool viLocale) => viLocale ? vi : en;
}

class PlannedWorkout {
  final int weekday;
  final String focus;
  final List<Exercise> exercises;
  final int sets, reps;
  const PlannedWorkout(this.weekday, this.focus, this.exercises, this.sets, this.reps);
}

class PersonalPlan {
  final List<PlannedWorkout> workouts;
  final List<SuggestedMeal> meals; // breakfast, lunch, dinner
  final PlanPreferences preferences;
  const PersonalPlan(this.workouts, this.meals, this.preferences);
}

class PersonalPlanGenerator {
  static const _mealChoices = <List<SuggestedMeal>>[
    [
      SuggestedMeal('Yến mạch và chuối', 'Oatmeal and banana'),
      SuggestedMeal('Trứng, khoai lang và chuối', 'Egg, sweet potato and banana', allergens: {'egg'}),
      SuggestedMeal('Sữa chua Hy Lạp, yến mạch và chuối', 'Greek yogurt, oatmeal and banana', allergens: {'milk'}),
    ],
    [
      SuggestedMeal('Cơm gạo lứt, ức gà và bông cải', 'Brown rice, chicken and broccoli', vegetarian: false),
      SuggestedMeal('Cơm gạo lứt, trứng và bông cải', 'Brown rice, egg and broccoli', allergens: {'egg'}),
      SuggestedMeal('Cơm gạo lứt, bông cải và nguồn đạm thực vật phù hợp', 'Brown rice, broccoli and a suitable plant protein'),
    ],
    [
      SuggestedMeal('Cá hồi, khoai lang và cà rốt', 'Salmon, sweet potato and carrot', allergens: {'fish'}, vegetarian: false),
      SuggestedMeal('Trứng, khoai lang và bông cải', 'Egg, sweet potato and broccoli', allergens: {'egg'}),
      SuggestedMeal('Khoai lang, bông cải và nguồn đạm thực vật phù hợp', 'Sweet potato, broccoli and a suitable plant protein'),
    ],
  ];

  static PersonalPlan generate(UserProfile profile, PlanPreferences p, List<Exercise> catalog) {
    final available = catalog.where((e) {
      if (p.equipment == 'body_weight') return e.equipment == 'body weight';
      if (p.equipment == 'dumbbell') return e.equipment == 'body weight' || e.equipment == 'dumbbell';
      return true;
    }).toList();
    // Starter movements with existing in-app instructions and pose rules come first.
    if (p.experience == 'beginner') {
      const starterIds = ['0493', '3211', '3119', '3013', '0274', '0662', '3470', '0630', '3224', '0001'];
      int rank(Exercise e) {
        final i = starterIds.indexOf(e.id);
        return i < 0 ? 100 : i;
      }
      available.sort((a, b) => rank(a).compareTo(rank(b)));
    }
    final pool = available;
    final days = [...p.weekdays]..sort();
    final workouts = <PlannedWorkout>[];
    final used = <String>{};
    for (var i = 0; i < days.length; i++) {
      final focus = profile.goal == 'build_muscle' && days.length >= 4
          ? (i.isEven ? 'upper' : 'lower')
          : ['fullbody', 'lower', 'upper'][i % 3];
      final groups = switch (focus) {
        'upper' => ['chest', 'back', 'shoulders', 'upper arms'],
        'lower' => ['upper legs', 'lower legs', 'waist'],
        _ => ['chest', 'back', 'upper legs', 'waist'],
      };
      final count = p.minutesPerSession == 20 ? 3 : p.minutesPerSession == 30 ? 4 : 5;
      final picked = <Exercise>[];
      for (final group in groups) {
        final candidates = pool.where((e) => e.bodyPart == group && !used.contains(e.id)).toList();
        if (candidates.isEmpty) continue;
        final chosen = candidates.first;
        picked.add(chosen);
        used.add(chosen.id);
        if (picked.length == count) break;
      }
      for (final e in pool) {
        if (picked.length == count) break;
        if (!used.contains(e.id) && groups.contains(e.bodyPart)) {
          picked.add(e);
          used.add(e.id);
        }
      }
      workouts.add(PlannedWorkout(days[i], focus, picked, p.experience == 'beginner' ? 2 : 3, p.experience == 'beginner' ? 8 : 10));
    }
    final breakfast = _mealChoices.first;
    final breakfastOrder = switch (profile.goal) {
      'build_muscle' => [breakfast[2], breakfast[1], breakfast[0]],
      'lose_fat' => [breakfast[1], breakfast[2], breakfast[0]],
      _ => breakfast,
    };
    final meals = <SuggestedMeal>[
      for (final options in [breakfastOrder, ..._mealChoices.skip(1)])
        options.firstWhere(
          (m) => (p.diet != 'vegetarian' || m.vegetarian) && m.allergens.intersection(p.allergies).isEmpty,
          orElse: () => options.last,
        ),
    ];
    return PersonalPlan(workouts, meals, p);
  }
}
