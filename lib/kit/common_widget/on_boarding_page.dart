import 'package:material_ui/material_ui.dart';

import '../common/colo_extension.dart';

class OnBoardingPage extends StatelessWidget {
  final Map pObj;
  const OnBoardingPage({super.key, required this.pObj});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    return SizedBox(
      width: media.width,
      height: media.height,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              pObj['image'].toString(),
              width: media.width,
              cacheWidth: (media.width * MediaQuery.devicePixelRatioOf(context)).round(),
              fit: BoxFit.fitWidth,
            ),
            SizedBox(height: media.width * 0.1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                pObj['title'].toString(),
                style: TextStyle(
                  color: TColor.black,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                pObj['subtitle'].toString(),
                style: TextStyle(color: TColor.gray, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
