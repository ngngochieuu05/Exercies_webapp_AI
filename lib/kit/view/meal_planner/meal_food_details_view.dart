import 'package:material_ui/material_ui.dart';
import 'package:exercies_app_vlm/data/food_repository.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/meal_category_cell.dart';
import '../../common_widget/meal_recommed_cell.dart';
import '../../common_widget/popular_meal_row.dart';
import 'food_info_details_view.dart';

List<Map<String, dynamic>> foodCatalog(BuildContext context) => [
  for (final f in FoodRepository.foods.value)
    f.portion(Localizations.localeOf(context).languageCode == 'vi', 100),
];

class MealFoodDetailsView extends StatefulWidget {
  final Map eObj;
  const MealFoodDetailsView({super.key, required this.eObj});

  @override
  State<MealFoodDetailsView> createState() => _MealFoodDetailsViewState();
}

class _MealFoodDetailsViewState extends State<MealFoodDetailsView> {
  String _query = '';
  int _category = 0;
  String? _error;
  bool _loading = true;
  bool get vi => Localizations.localeOf(context).languageCode == 'vi';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      await FoodRepository.load();
    } catch (_) {
      _error = vi ? 'Không tải được danh mục món ăn' : 'Could not load food catalog';
    }
    if (mounted) setState(() => _loading = false);
  }

  void _open(Map<String, dynamic> food) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => FoodInfoDetailsView(dObj: food, mObj: widget.eObj),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final all = foodCatalog(context);
    final categories = [
      {'name': vi ? 'Tất cả' : 'All', 'image': 'assets/kit/img/c_1.png'},
      {'name': vi ? 'Giàu đạm' : 'Protein', 'image': 'assets/kit/img/proteins.png'},
      {'name': vi ? 'Ít calo' : 'Low cal', 'image': 'assets/kit/img/burn.png'},
      {'name': vi ? 'Ít carb' : 'Low carb', 'image': 'assets/kit/img/carbo.png'},
    ];
    final rows = all.where((f) {
      final food = f['food'] as Food;
      final matchesCategory = switch (_category) {
        1 => food.protein >= 10,
        2 => food.kcal <= 100,
        3 => food.carbs <= 10,
        _ => true,
      };
      return matchesCategory && '${f['name']}'.toLowerCase().contains(_query.trim().toLowerCase());
    }).toList();
    return Scaffold(
      backgroundColor: TColor.white,
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        title: Text('${widget.eObj['name']}', style: TextStyle(
          color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700,
        )),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            width: 40, height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: TColor.lightGray, borderRadius: BorderRadius.circular(10)),
            child: Image.asset('assets/kit/img/black_btn.png', width: 15, height: 15),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_error!),
                  TextButton(onPressed: _load, child: Text(vi ? 'Thử lại' : 'Retry')),
                ]))
              : SingleChildScrollView(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SizedBox(height: 12),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: TColor.card,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
                      ),
                      child: TextField(
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          prefixIcon: Image.asset('assets/kit/img/search.png', width: 25, height: 25),
                          hintText: vi ? 'Tìm món ăn' : 'Search foods',
                        ),
                        onChanged: (text) => setState(() => _query = text),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(vi ? 'Danh mục' : 'Category',
                        style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 108,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        itemBuilder: (context, index) => InkWell(
                          onTap: () => setState(() => _category = index),
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _category == index ? TColor.primaryColor1 : Colors.transparent,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: MealCategoryCell(cObj: categories[index], index: index),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_query.trim().isEmpty && rows.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(vi ? 'Món ăn trong danh mục' : 'Foods in the catalog',
                          style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 270,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          scrollDirection: Axis.horizontal,
                          itemCount: rows.length < 3 ? rows.length : 3,
                          itemBuilder: (context, index) {
                            final food = rows[index];
                            return MealRecommendCell(
                              fObj: food, index: index, onPressed: () => _open(food),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(vi ? 'Danh sách món ăn' : 'All foods',
                        style: TextStyle(color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: rows.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Center(child: Text(vi ? 'Không có món phù hợp' : 'No matching foods')),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: rows.length,
                              itemBuilder: (context, index) {
                                final food = rows[index];
                                return InkWell(
                                  onTap: () => _open(food),
                                  child: PopularMealRow(mObj: food, onPressed: () => _open(food)),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 20),
                  ]),
                ),
    );
  }
}
