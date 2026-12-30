import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:exercies_app_vlm/features/notifications/reminders.dart';
import 'package:exercies_app_vlm/models/activity_store.dart';
import 'package:exercies_app_vlm/models/food_repository.dart';

export 'package:exercies_app_vlm/models/activity_store.dart' show MealEntry, MealTotals, mealSlots, dayOf;
export 'package:exercies_app_vlm/models/food_repository.dart' show Food;

enum ReminderResult { off, set, cancelled, failed }

/// Bộ điều khiển trang Bữa ăn: giữ trạng thái và logic, view chỉ hiển thị.
/// Nhập khách/đã đăng nhập do MealStore xử lý; controller chỉ gọi qua.
class MealController extends ChangeNotifier {
  MealController() {
    MealStore.meals.addListener(_changed);
    MealStore.error.addListener(_changed);
    FoodRepository.foods.addListener(_changed);
  }

  static const target = MealStore.target;
  static const _defaultHours = {'breakfast': 7, 'lunch': 12, 'snack': 16, 'dinner': 19};

  final DateTime today = dayOf(DateTime.now());
  final Set<String> _savingCompletion = {};
  int _days = 7; // biểu đồ: 7 (tuần) hoặc 30 (tháng)
  String? _slot; // lọc bữa hôm nay; null = tất cả
  DateTime _selectedDate = DateTime.now();
  bool _foodsLoading = false;
  bool _foodsFailed = false;
  bool _disposed = false;

  void _changed() { if (!_disposed) notifyListeners(); }

  @override
  void dispose() {
    _disposed = true;
    MealStore.meals.removeListener(_changed);
    MealStore.error.removeListener(_changed);
    FoodRepository.foods.removeListener(_changed);
    super.dispose();
  }

  // ---- trạng thái ----
  int get days => _days;
  String? get slot => _slot;
  DateTime get selectedDate => _selectedDate;
  bool get foodsLoading => _foodsLoading;
  bool get foodsFailed => _foodsFailed;
  String? get error => MealStore.error.value;
  List<MealEntry> get meals => MealStore.meals.value;
  List<Food> get foods => FoodRepository.foods.value;
  int get foodCount => foods.length;
  bool isSaving(String id) => _savingCompletion.contains(id);

  void setDays(int? v) { _days = v ?? 7; notifyListeners(); }
  void setSlot(String? v) { _slot = (v == null || v.isEmpty) ? null : v; notifyListeners(); }
  void selectDate(DateTime d) { _selectedDate = d; notifyListeners(); }

  // ---- dữ liệu dẫn xuất ----
  List<MealEntry> todayMeals() => MealStore.forDay(meals, today, slot: _slot);
  List<MealEntry> mealsOn(DateTime day, {String? slot}) => MealStore.forDay(meals, day, slot: slot);
  MealTotals totalsOn(DateTime day) => MealTotals.of(mealsOn(day));
  static MealTotals totalsOf(List<MealEntry> l) => MealTotals.of(l);

  /// % mục tiêu kcal/ngày, chặn ở 110 cho vừa trục biểu đồ.
  List<double> chartPercents() => [
        for (final k in MealStore.kcalLastDays(meals, today, _days)) (k * 100 / target.kcal).clamp(0, 110).toDouble(),
      ];

  static String hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // ---- danh mục món ----
  List<Map<String, dynamic>> catalog(bool vi) => [for (final f in foods) f.portion(vi, 100)];

  List<Map<String, dynamic>> filteredCatalog(bool vi, {String query = '', int category = 0}) {
    final q = query.trim().toLowerCase();
    return catalog(vi).where((f) {
      final food = f['food'] as Food;
      final ok = switch (category) {
        1 => food.protein >= 10,
        2 => food.kcal <= 100,
        3 => food.carbs <= 10,
        _ => true,
      };
      return ok && '${f['name']}'.toLowerCase().contains(q);
    }).toList();
  }

  // ---- khẩu phần ----
  static double? parseGrams(String text) => double.tryParse(text.replaceAll(',', '.'));
  static bool validGrams(double? g) => g != null && g.isFinite && g > 0 && g <= 5000;
  static Map<String, dynamic> portion(Food food, bool vi, String gramsText) {
    final g = parseGrams(gramsText);
    return food.portion(vi, validGrams(g) ? g! : 100);
  }

  static TimeOfDay defaultTime(String slot) => TimeOfDay(hour: _defaultHours[slot] ?? 7, minute: 0);

  // ---- tải dữ liệu ----
  Future<void> loadMeals() => MealStore.load();

  Future<void> loadFoods() async {
    _foodsLoading = true;
    _foodsFailed = false;
    _changed();
    try {
      await FoodRepository.load();
    } catch (_) {
      _foodsFailed = true;
    }
    _foodsLoading = false;
    _changed();
  }

  // ---- thao tác ----
  /// Đánh dấu hoàn thành; trả false nếu lưu lỗi.
  Future<bool> toggleCompletion(MealEntry meal) async {
    if (_savingCompletion.contains(meal.id)) return true;
    _savingCompletion.add(meal.id);
    _changed();
    try {
      await MealStore.save(meal.copyWith(completed: !meal.completed));
      return true;
    } catch (_) {
      return false;
    } finally {
      _savingCompletion.remove(meal.id);
      _changed();
    }
  }

  /// Bật nhắc: chọn giờ rồi đặt thông báo một lần; đang bật thì tắt.
  /// [pickTime] do view cung cấp (hộp chọn giờ); [title] và [body] dựng thông báo.
  Future<(ReminderResult, DateTime?)> toggleReminder(
    MealEntry e, {
    required Future<TimeOfDay?> Function(TimeOfDay initial) pickTime,
    required String title,
    required String Function(MealEntry) body,
  }) async {
    final id = Reminders.idFor(e.id, 2);
    if (e.remind) {
      try { await MealStore.save(e.copyWith(remind: false)); } catch (_) { return (ReminderResult.failed, null); }
      await Reminders.cancel([id]);
      return (ReminderResult.off, null);
    }
    final t = await pickTime(TimeOfDay.fromDateTime(e.at));
    if (t == null) return (ReminderResult.cancelled, null);
    final n = e.copyWith(at: DateTime(e.at.year, e.at.month, e.at.day, t.hour, t.minute), remind: true);
    try { await MealStore.save(n); } catch (_) { return (ReminderResult.failed, null); }
    await Reminders.once(id, title, body(n), n.at);
    return (ReminderResult.set, n.at);
  }

  Future<bool> deleteMeal(MealEntry e) async {
    try {
      await MealStore.remove(e.id);
      await Reminders.cancel([Reminders.idFor(e.id, 2)]);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Thêm [food] với [grams] vào bữa [slot] ngày [day] lúc [time]. Ném lỗi nếu lưu thất bại.
  Future<void> addMeal(Food food, double grams, bool vi, String slot, DateTime day, TimeOfDay time) {
    final p = food.portion(vi, grams);
    return MealStore.save(MealEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: '${p['name']} (${p['grams']} g)',
      image: food.image,
      slot: slot,
      at: DateTime(day.year, day.month, day.day, time.hour, time.minute),
      foodId: food.id,
      grams: p['grams'],
      kcal: p['kcal_n'],
      protein: p['protein'],
      fat: p['fat'],
      carbs: p['carbs'],
    ));
  }
}
