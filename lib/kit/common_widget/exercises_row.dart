import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:material_ui/material_ui.dart';

class ExercisesRow extends StatelessWidget {
  final Map eObj;
  final VoidCallback onPressed;
  const ExercisesRow({super.key, required this.eObj, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    // Cả dòng bấm được (bản gốc chỉ có mũi tên bên phải).
    return InkWell(
      onTap: onPressed,
      child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Image.asset(
              eObj["image"].toString(),
              width: 60,
              height: 60,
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
                eObj["title"].toString(),
                style: TextStyle(color: TColor.black, fontSize: 14, fontWeight: FontWeight.w500),
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    eObj["value"].toString(),
                    style: TextStyle(color: TColor.gray, fontSize: 12),
                  ),
                  if (eObj["has_video"] == true)
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_circle_outline, size: 15),
                        SizedBox(width: 3),
                        Text('Video', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                ],
              ),
            ],
          )),
          IconButton(
              onPressed: onPressed,
              icon: Image.asset(
                "assets/kit/img/next_go.png",
                width: 20,
                height: 20,
                fit: BoxFit.contain,
              ))
        ],
      ),
    ));
  }
}
