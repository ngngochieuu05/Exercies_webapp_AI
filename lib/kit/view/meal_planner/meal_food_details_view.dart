import 'package:exercies_app_vlm/kit/common_widget/meal_recommed_cell.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/meal_category_cell.dart';
import '../../common_widget/popular_meal_row.dart';
import 'food_info_details_view.dart';

/// Danh sách món của kit kèm dinh dưỡng ước tính cho 1 phần (kcal, g đạm/béo/tinh bột).
/// "recipe": món có công thức mẫu (bánh pancake) trong màn chi tiết.
List<Map<String, dynamic>> foodCatalog(BuildContext context) {
  final l = context.l10n;
  Map<String, dynamic> f(String name, String image, String size, int mins, int kcal, int p, int fat, int c,
          {String? big, bool popular = true, bool recipe = false}) =>
      {
        "name": name,
        "image": image,
        "b_image": big ?? image,
        "size": size,
        "time": l.kitFoodMins(mins),
        "kcal": "${kcal}kCal",
        "kcal_n": kcal,
        "protein": p,
        "fat": fat,
        "carbs": c,
        "popular": popular,
        "recipe": recipe,
      };
  return [
    f(l.kitFoodBlueberryPancake, "assets/kit/img/f_1.png", l.kitFoodMedium, 30, 230, 6, 9, 32,
        big: "assets/kit/img/pancake_1.png", recipe: true),
    f(l.kitFoodSalmonNigiri, "assets/kit/img/f_2.png", l.kitFoodMedium, 20, 120, 8, 3, 15, big: "assets/kit/img/nigiri.png"),
    f(l.kitFoodHoneyPancake, "assets/kit/img/rd_1.png", l.kitFoodEasy, 30, 180, 5, 6, 27, popular: false, recipe: true),
    f(l.kitFoodCanaiBread, "assets/kit/img/m_4.png", l.kitFoodEasy, 20, 230, 5, 10, 30, popular: false),
    f(l.kitFoodChickenSteak, "assets/kit/img/chicken.png", l.kitFoodMedium, 25, 280, 30, 14, 2),
    f(l.kitFoodSalad, "assets/kit/img/salad.png", l.kitFoodEasy, 10, 150, 3, 10, 12),
    f(l.kitFoodOatmeal, "assets/kit/img/oatmeal.png", l.kitFoodEasy, 10, 150, 5, 3, 27),
    f(l.kitFoodApplePie, "assets/kit/img/apple_pie.png", l.kitFoodMedium, 45, 300, 3, 14, 43),
    f(l.kitFoodMilk, "assets/kit/img/glass-of-milk 1.png", l.kitFoodEasy, 1, 100, 8, 2, 12),
    f(l.kitFoodLowfatMilk, "assets/kit/img/m_2.png", l.kitFoodEasy, 1, 80, 8, 1, 12),
    f(l.kitFoodCoffee, "assets/kit/img/coffee.png", l.kitFoodEasy, 5, 5, 0, 0, 1),
    f(l.kitFoodOrange, "assets/kit/img/orange.png", l.kitFoodEasy, 1, 60, 1, 0, 15),
  ];
}

class MealFoodDetailsView extends StatefulWidget {
  /// name: nhãn bữa, slot: breakfast|lunch|snack|dinner, date: ngày thêm món.
  final Map eObj;
  const MealFoodDetailsView({super.key, required this.eObj});

  @override
  State<MealFoodDetailsView> createState() => _MealFoodDetailsViewState();
}

class _MealFoodDetailsViewState extends State<MealFoodDetailsView> {
  TextEditingController txtSearch = TextEditingController();

  List get categoryArr => [
    {"name": context.l10n.kitFoodSalad, "image": "assets/kit/img/c_1.png"},
    {"name": context.l10n.kitFoodCake, "image": "assets/kit/img/c_2.png"},
    {"name": context.l10n.kitFoodPie, "image": "assets/kit/img/c_3.png"},
    {"name": context.l10n.kitFoodSmoothies, "image": "assets/kit/img/c_4.png"},
    {"name": context.l10n.kitFoodSalad, "image": "assets/kit/img/c_1.png"},
    {"name": context.l10n.kitFoodCake, "image": "assets/kit/img/c_2.png"},
    {"name": context.l10n.kitFoodPie, "image": "assets/kit/img/c_3.png"},
    {"name": context.l10n.kitFoodSmoothies, "image": "assets/kit/img/c_4.png"},
  ];

  /// Lọc theo ô tìm kiếm (không phân biệt hoa thường).
  List<Map<String, dynamic>> get _matches {
    final q = txtSearch.text.trim().toLowerCase();
    return [for (final f in foodCatalog(context)) if (q.isEmpty || '${f["name"]}'.toLowerCase().contains(q)) f];
  }

  List get popularArr => [for (final f in _matches) if (f["popular"] == true) f];

  List get recommendArr => [for (final f in _matches) if (f["popular"] != true) f];

  void _open(Map fObj) => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => FoodInfoDetailsView(dObj: fObj, mObj: widget.eObj)),
      );

  @override
  void dispose() {
    txtSearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: TColor.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              "assets/kit/img/black_btn.png",
              width: 15,
              height: 15,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          widget.eObj["name"].toString(),
          style: TextStyle(
            color: TColor.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      backgroundColor: TColor.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: TColor.card,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: txtSearch,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        prefixIcon: Image.asset(
                          "assets/kit/img/search.png",
                          width: 25,
                          height: 25,
                        ),
                        hintText: context.l10n.kitMealSearchPancake,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.kitMealCategory,
                    style: TextStyle(
                      color: TColor.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 120,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                scrollDirection: Axis.horizontal,
                itemCount: categoryArr.length,
                itemBuilder: (context, index) {
                  var cObj = categoryArr[index] as Map? ?? {};
                  return MealCategoryCell(cObj: cObj, index: index);
                },
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                context.l10n.kitMealRecommendation,
                style: TextStyle(
                  color: TColor.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              height: media.width * 0.6,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                scrollDirection: Axis.horizontal,
                itemCount: recommendArr.length,
                itemBuilder: (context, index) {
                  var fObj = recommendArr[index] as Map? ?? {};
                  return MealRecommendCell(fObj: fObj, index: index, onPressed: () => _open(fObj));
                },
              ),
            ),
            SizedBox(height: media.width * 0.05),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                context.l10n.kitMealPopular,
                style: TextStyle(
                  color: TColor.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: popularArr.length,
              itemBuilder: (context, index) {
                var fObj = popularArr[index] as Map? ?? {};
                return InkWell(
                  onTap: () => _open(fObj),
                  child: PopularMealRow(mObj: fObj, onPressed: () => _open(fObj)),
                );
              },
            ),
            SizedBox(height: media.width * 0.05),
          ],
        ),
      ),
    );
  }
}
