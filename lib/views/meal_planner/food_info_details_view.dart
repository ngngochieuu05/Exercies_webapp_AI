import '../common/app_popup.dart';
import '../common/colo_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:exercies_app_vlm/controllers/meal_controller.dart';
import '../widgets/food_photo.dart';
import 'package:url_launcher/url_launcher.dart';

class FoodInfoDetailsView extends StatefulWidget {
  final Map mObj, dObj;
  const FoodInfoDetailsView({super.key, required this.dObj, required this.mObj});

  @override
  State<FoodInfoDetailsView> createState() => _FoodInfoDetailsViewState();
}

class _FoodInfoDetailsViewState extends State<FoodInfoDetailsView> {
  final _grams = TextEditingController(text: '100');
  final _c = MealController();
  bool _saving = false;
  bool get vi => Localizations.localeOf(context).languageCode == 'vi';
  Food get food => widget.dObj['food'] as Food;
  double? get grams => MealController.parseGrams(_grams.text);
  bool get valid => MealController.validGrams(grams);

  @override
  void dispose() {
    _grams.dispose();
    _c.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (!valid || _saving) return;
    final slot = '${widget.mObj['slot'] ?? 'breakfast'}';
    final day = widget.mObj['date'] as DateTime? ?? DateTime.now();
    final time = await showTimePicker(context: context, initialTime: MealController.defaultTime(slot));
    if (time == null || !mounted) return;
    setState(() => _saving = true);
    try {
      await _c.addMeal(food, grams!, vi, slot, day, time);
      if (!mounted) return;
      AppPopup.show(context, vi ? 'Đã lưu bữa ăn' : 'Meal saved');
      Navigator.of(context)..pop()..pop();
    } catch (_) {
      if (mounted) {
        AppPopup.show(context, vi
            ? 'Chưa lưu được. Kiểm tra kết nối và thử lại.'
            : 'Save failed. Check connection and retry.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _nutrition(String image, String value, String label) => Container(
    width: 132,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    decoration: BoxDecoration(
      color: TColor.lightGray,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(children: [
      Image.asset(image, width: 24, height: 24, errorBuilder: (_, _, _) => const Icon(Icons.restaurant, size: 24)),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: TextStyle(color: TColor.black, fontSize: 13, fontWeight: FontWeight.w700)),
        Text(label, style: TextStyle(color: TColor.gray, fontSize: 11)),
      ])),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final p = MealController.portion(food, vi, _grams.text);
    final media = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: TColor.white,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: media.width * 0.62,
          backgroundColor: TColor.primaryColor2,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
              width: 40, height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(10)),
              child: Image.asset('assets/kit/img/black_btn.png', width: 15, height: 15),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(gradient: LinearGradient(colors: TColor.primaryG)),
              child: SafeArea(child: Stack(alignment: Alignment.center, children: [
                Container(
                  width: media.width * 0.52,
                  height: media.width * 0.52,
                  decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                ),
                FoodPhoto(food: food, width: media.width * 0.50, height: media.width * 0.50),
              ])),
            ),
          ),
        ),
        SliverToBoxAdapter(child: Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          decoration: BoxDecoration(
            color: TColor.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p['name'], style: TextStyle(color: TColor.black, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(vi ? 'Ảnh minh họa' : 'Illustration', style: TextStyle(color: TColor.gray, fontSize: 12)),
            if (foodPhotoCredits.containsKey(food.id))
              TextButton(
                onPressed: () => launchUrl(Uri.parse(foodPhotoCredits[food.id]!.page)),
                child: Text('${vi ? 'Ảnh' : 'Photo'}: ${foodPhotoCredits[food.id]!.author} · CC BY-SA 4.0'),
              ),
            const SizedBox(height: 24),
            Text(vi ? 'Dinh dưỡng' : 'Nutrition',
              style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            Wrap(spacing: 10, runSpacing: 10, children: [
              _nutrition('assets/kit/img/burn.png', '${p['kcal']}', vi ? 'Năng lượng' : 'Energy'),
              _nutrition('assets/kit/img/proteins.png', '${p['protein']} g', 'Protein'),
              _nutrition('assets/kit/img/egg.png', '${p['fat']} g', vi ? 'Chất béo' : 'Fat'),
              _nutrition('assets/kit/img/carbo.png', '${p['carbs']} g', vi ? 'Tinh bột' : 'Carbs'),
            ]),
            const SizedBox(height: 26),
            Text(vi ? 'Khẩu phần' : 'Portion',
              style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextField(
              controller: _grams,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: vi ? 'Khối lượng ăn được (g)' : 'Edible portion (g)',
                errorText: valid ? null : (vi ? 'Nhập từ 0 đến 5000 g (lớn hơn 0)' : 'Enter more than 0 and up to 5000 g'),
                filled: true,
                fillColor: TColor.lightGray,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Text(
              vi
                  ? 'Số liệu làm tròn theo khẩu phần. Cân đúng thực phẩm và trạng thái chế biến ghi trong tên.'
                  : 'Rounded for this portion. Weigh the food in the preparation state described in its name.',
              style: TextStyle(color: TColor.gray, fontSize: 12),
            ),
          ]),
        )),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: valid && !_saving ? _add : null,
            child: Text(_saving ? '…' : (vi ? 'Thêm vào bữa ăn' : 'Add to meal')),
          ),
        ),
      ),
    );
  }
}
