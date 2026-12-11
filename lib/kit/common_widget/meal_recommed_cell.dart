import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/kit/common_widget/round_button.dart';
import 'package:material_ui/material_ui.dart';
import '../../data/food_repository.dart';
import 'food_photo.dart';

import '../common/colo_extension.dart';

class MealRecommendCell extends StatelessWidget {
  final Map fObj;
  final int index;
  final VoidCallback onPressed;
  const MealRecommendCell({super.key, required this.index, required this.fObj, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    bool isEvent = index % 2 == 0;
    return Container(
      margin: const EdgeInsets.all(5),
      width: media.width * 0.5,
      decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isEvent
                ? [
                    TColor.primaryColor2.withValues(alpha: 0.5),
                    TColor.primaryColor1.withValues(alpha: 0.5)
                  ]
                : [
                    TColor.secondaryColor2.withValues(alpha: 0.5),
                    TColor.secondaryColor1.withValues(alpha: 0.5)
                  ],
          ),
          borderRadius:  BorderRadius.circular(25)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FoodPhoto(
                food: fObj['food'] as Food,
                width: media.width * 0.25,
                height: media.width * 0.25,
              ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              fObj["name"],
              style: TextStyle(
                  color: TColor.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              "${fObj["kcal"]} / 100 g",
              style: TextStyle(color: TColor.gray, fontSize: 12),
            ),
          ),
          const SizedBox(
            height: 15,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: SizedBox(
              width: 90,
              height: 35,
              child: RoundButton(
                  fontSize: 12,
                  type: isEvent
                      ? RoundButtonType.bgGradient
                      : RoundButtonType.bgSGradient,
                  title: context.l10n.kitCommonView,
                  onPressed: onPressed),
            ),
          ),
        ],
      ),
    );
  }
}
