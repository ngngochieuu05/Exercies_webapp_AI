import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide Session;
import 'session.dart';

class Food {
  final int id;
  final String nameVi, nameEn, image, sourceUrl;
  final double kcal, protein, fat, carbs;
  const Food({required this.id, required this.nameVi, required this.nameEn,
    required this.image, required this.sourceUrl, required this.kcal,
    required this.protein, required this.fat, required this.carbs});
  factory Food.fromJson(Map<String, dynamic> j) => Food(
    id: (j['id'] as num).toInt(), nameVi: j['name_vi'], nameEn: j['name_en'],
    image: j['image'], sourceUrl: j['source_url'],
    kcal: (j['kcal_100g'] as num).toDouble(), protein: (j['protein_100g'] as num).toDouble(),
    fat: (j['fat_100g'] as num).toDouble(), carbs: (j['carbs_100g'] as num).toDouble());
  Map<String, dynamic> portion(bool vi, double grams) {
    if (!grams.isFinite || grams <= 0 || grams > 5000) throw ArgumentError('Invalid grams');
    int scale(double n) => (n * grams / 100).round();
    return {'food_id': id, 'grams': grams, 'name': vi ? nameVi : nameEn,
      'image': image, 'b_image': image, 'size': '$grams g', 'time': '100 g',
      'kcal': '${scale(kcal)} kcal', 'kcal_n': scale(kcal), 'protein': scale(protein),
      'fat': scale(fat), 'carbs': scale(carbs), 'source_url': sourceUrl, 'food': this};
  }
}

class FoodRepository {
  static final foods = ValueNotifier<List<Food>>([]);
  static Future<void> load() async {
    if (!Session.configured) throw StateError('Supabase is not configured');
    final rows = await Supabase.instance.client.from('foods').select().order('id');
    foods.value = rows.map(Food.fromJson).toList();
  }
}
