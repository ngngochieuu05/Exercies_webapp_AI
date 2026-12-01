import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:material_ui/material_ui.dart';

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
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 55,
                width: 55,
                decoration: BoxDecoration(
                    color: index % 2 == 0 ? TColor.primaryColor2.withOpacity(0.4) : TColor.secondaryColor2.withOpacity(0.4) ,
                    borderRadius: BorderRadius.circular(10)),
                  alignment: Alignment.center,
                child: Image.asset(
                  mObj["image"].toString(),
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                ),
              ),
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
