import 'package:material_ui/material_ui.dart';
import 'package:exercies_app_vlm/data/activity_store.dart';
import 'package:exercies_app_vlm/data/food_repository.dart';

class FoodInfoDetailsView extends StatefulWidget {
  final Map mObj, dObj;
  const FoodInfoDetailsView({super.key, required this.dObj, required this.mObj});
  @override
  State<FoodInfoDetailsView> createState() => _FoodInfoDetailsViewState();
}
class _FoodInfoDetailsViewState extends State<FoodInfoDetailsView> {
  final _grams = TextEditingController(text: '100');
  bool _saving = false;
  bool get vi => Localizations.localeOf(context).languageCode == 'vi';
  Food get food => widget.dObj['food'] as Food;
  double? get grams => double.tryParse(_grams.text.replaceAll(',', '.'));
  bool get valid => grams != null && grams!.isFinite && grams! > 0 && grams! <= 5000;
  @override
  void dispose() { _grams.dispose(); super.dispose(); }
  Future<void> _add() async {
    if (!valid || _saving) return;
    final portion = food.portion(vi, grams!);
    final slot = '${widget.mObj['slot'] ?? 'breakfast'}';
    final day = widget.mObj['date'] as DateTime? ?? DateTime.now();
    final time = await showTimePicker(context: context, initialTime: TimeOfDay(hour: {'breakfast': 7, 'lunch': 12, 'snack': 16, 'dinner': 19}[slot] ?? 7, minute: 0));
    if (time == null || !mounted) return;
    setState(() => _saving = true);
    try {
      await MealStore.save(MealEntry(id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: '${portion['name']} (${portion['grams']} g)', image: food.image, slot: slot,
        at: DateTime(day.year, day.month, day.day, time.hour, time.minute),
        foodId: food.id, grams: portion['grams'], kcal: portion['kcal_n'],
        protein: portion['protein'], fat: portion['fat'], carbs: portion['carbs']));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(vi ? 'Đã lưu bữa ăn' : 'Meal saved')));
      Navigator.of(context)..pop()..pop();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(vi ? 'Chưa lưu được. Kiểm tra kết nối và thử lại.' : 'Save failed. Check connection and retry.')));
    } finally { if (mounted) setState(() => _saving = false); }
  }
  @override
  Widget build(BuildContext context) {
    final p = food.portion(vi, valid ? grams! : 100);
    return Scaffold(appBar: AppBar(title: Text(p['name'])), body: ListView(padding: const EdgeInsets.all(20), children: [
      Image.asset(food.image, height: 160, errorBuilder: (_, _, _) => const Icon(Icons.restaurant, size: 80)),
      Text(vi ? 'Ảnh minh họa' : 'Illustration', textAlign: TextAlign.center),
      const SizedBox(height: 20),
      TextField(controller: _grams, keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: vi ? 'Khối lượng ăn được (g)' : 'Edible portion (g)', errorText: valid ? null : (vi ? 'Nhập từ 0 đến 5000 g (lớn hơn 0)' : 'Enter more than 0 and up to 5000 g')),
        onChanged: (_) => setState(() {})),
      const SizedBox(height: 20),
      Text('${p['kcal']} • Protein ${p['protein']} g • Fat ${p['fat']} g • Carbs ${p['carbs']} g'),
      const SizedBox(height: 12),
      Text(vi ? 'Số liệu làm tròn theo khẩu phần. Cân đúng thực phẩm và trạng thái chế biến ghi trong tên.' : 'Rounded for this portion. Weigh the food in the preparation state described in its name.'),
      const SizedBox(height: 20),
      const Text('USDA FoodData Central • SR Legacy (04/2018)'),
      SelectableText(food.sourceUrl),
      const SizedBox(height: 24),
      FilledButton(onPressed: valid && !_saving ? _add : null, child: Text(_saving ? '…' : (vi ? 'Thêm vào bữa ăn' : 'Add to meal'))),
    ]));
  }
}
