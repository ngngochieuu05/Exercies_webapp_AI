import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:material_ui/material_ui.dart';

import '../common/common.dart';

class TodayMealRow extends StatelessWidget {
  final Map mObj;
  final bool remind; // đang bật nhắc
  final bool completed;
  final VoidCallback onBell;
  final VoidCallback? onComplete;
  const TodayMealRow({super.key, required this.mObj, required this.remind, required this.completed, required this.onBell, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: TColor.card,
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)]),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset(
                mObj["image"].toString(),
                width: 40,
                height: 40,
                fit: BoxFit.cover,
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
                        fontWeight: FontWeight.w500),
                  ),
                  Text(
                     "${getDayTitle(mObj["time"].toString())} | ${getStringDateToOtherFormate(mObj["time"].toString(), outFormatStr: "h:mm aa")}",
                    style: TextStyle(
                      color: TColor.gray,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: Localizations.localeOf(context).languageCode == 'vi'
                  ? (completed ? 'Đã hoàn thành' : 'Đánh dấu hoàn thành')
                  : (completed ? 'Completed' : 'Mark as completed'),
              onPressed: onComplete,
              icon: Icon(completed ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: completed ? Colors.green : TColor.gray),
            ),
            IconButton(
              onPressed: onBell,
              icon: Opacity(
                opacity: remind ? 1 : 0.35,
                child: Image.asset(
                  "assets/kit/img/bell.png",
                  width: 25,
                  height: 25,
                ),
              ),
            )
          ],
        ));
  }
}
