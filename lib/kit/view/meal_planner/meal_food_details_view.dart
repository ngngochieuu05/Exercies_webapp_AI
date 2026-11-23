import 'package:exercies_app_vlm/kit/common_widget/meal_recommed_cell.dart';
import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/meal_category_cell.dart';
import '../../common_widget/popular_meal_row.dart';
import 'food_info_details_view.dart';

class MealFoodDetailsView extends StatefulWidget {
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

  List get popularArr => [
    {
      "name": context.l10n.kitFoodBlueberryPancake,
      "image": "assets/kit/img/f_1.png",
      "b_image": "assets/kit/img/pancake_1.png",
      "size": context.l10n.kitFoodMedium,
      "time": context.l10n.kitFoodMins(30),
      "kcal": "230kCal",
    },
    {
      "name": context.l10n.kitFoodSalmonNigiri,
      "image": "assets/kit/img/f_2.png",
      "b_image": "assets/kit/img/nigiri.png",
      "size": context.l10n.kitFoodMedium,
      "time": context.l10n.kitFoodMins(20),
      "kcal": "120kCal",
    },
  ];

  List get recommendArr => [
    {
      "name": context.l10n.kitFoodHoneyPancake,
      "image": "assets/kit/img/rd_1.png",
      "size": context.l10n.kitFoodEasy,
      "time": context.l10n.kitFoodMins(30),
      "kcal": "180kCal",
    },
    {
      "name": context.l10n.kitFoodCanaiBread,
      "image": "assets/kit/img/m_4.png",
      "size": context.l10n.kitFoodEasy,
      "time": context.l10n.kitFoodMins(20),
      "kcal": "230kCal",
    },
  ];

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
        actions: [
          InkWell(
            onTap: () {},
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
                "assets/kit/img/more_btn.png",
                width: 15,
                height: 15,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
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
                color: TColor.white,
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
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 1,
                    height: 25,
                    color: TColor.gray.withOpacity(0.3),
                  ),
                  InkWell(
                    onTap: () {},
                    child: Image.asset(
                      "assets/kit/img/Filter.png",
                      width: 25,
                      height: 25,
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
                  return MealRecommendCell(fObj: fObj, index: index);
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
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            FoodInfoDetailsView(dObj: fObj, mObj: widget.eObj),
                      ),
                    );
                  },
                  child: PopularMealRow(mObj: fObj),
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
