import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/views/common/colo_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'food_photo.dart';

class MealFoodScheduleRow extends StatelessWidget {
  final Map mObj;
  final int index;
  final VoidCallback onRemind, onDelete;
  const MealFoodScheduleRow(
      {super.key, required this.mObj, required this.index, required this.onRemind, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Row(
          children: [
            FoodPhoto.fromMeal(
              foodId: mObj['food_id'] as int?,
              image: mObj['image'].toString(),
              width: 55,
              height: 55,
            ),
            const SizedBox(
              width: 15,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mObj["name"].toString(),
                    style: TextStyle(
                        color: TColor.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w700),
                  ),
                  Text(
                    mObj["time"].toString(),
                    style: TextStyle(
                      color: TColor.gray,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<int>(
              onSelected: (v) => v == 0 ? onRemind() : onDelete(),
              itemBuilder: (_) => [
                PopupMenuItem(value: 0, child: Text(context.l10n.kitActRemind)),
                PopupMenuItem(value: 1, child: Text(context.l10n.schedDelete)),
              ],
              icon: Image.asset(
                "assets/kit/img/next_go.png",
                width: 25,
                height: 25,
              ),
            )
          ],
        ));
  }
}
