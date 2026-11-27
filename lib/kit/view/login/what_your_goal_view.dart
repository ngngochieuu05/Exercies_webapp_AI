import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:exercies_app_vlm/kit/view/login/welcome_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/colo_extension.dart';
import '../../common_widget/round_button.dart';
import '../../../data/user_profile.dart';

class WhatYourGoalView extends StatefulWidget {
  const WhatYourGoalView({super.key});

  @override
  State<WhatYourGoalView> createState() => _WhatYourGoalViewState();
}

class _WhatYourGoalViewState extends State<WhatYourGoalView> {
  CarouselSliderController buttonCarouselController = CarouselSliderController();
  int _page = 0;

  /// Thẻ mục tiêu của kit -> mã mục tiêu lưu trong hồ sơ (cùng thứ tự với goalArr).
  static const _goalKeys = ['build_muscle', 'stay_fit', 'lose_fat'];

  List get goalArr => [
    {
      "image": "assets/kit/img/goal_1.png",
      "title": context.l10n.kitAuthGoal1,
      "subtitle":
          context.l10n.kitAuthGoal1Sub
    },
    {
      "image": "assets/kit/img/goal_2.png",
      "title": context.l10n.kitAuthGoal2,
      "subtitle":
          context.l10n.kitAuthGoal2Sub
    },
    {
      "image": "assets/kit/img/goal_3.png",
      "title": context.l10n.kitAuthGoal3,
      "subtitle":
          context.l10n.kitAuthGoal3Sub
    },
  ];

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: TColor.white,
      body: SafeArea(
          child: Stack(
        children: [
          Center(
            child: CarouselSlider(
              items: goalArr
                  .map(
                    (gObj) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: TColor.primaryG,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: EdgeInsets.symmetric(
                          vertical: media.width * 0.1, horizontal: 25),
                      alignment: Alignment.center,
                      child: FittedBox(
                        child: Column(
                          children: [
                            Image.asset(
                              gObj["image"].toString(),
                              width: media.width * 0.5,
                              fit: BoxFit.fitWidth,
                            ),
                            SizedBox(
                              height: media.width * 0.1,
                            ),
                            Text(
                              gObj["title"].toString(),
                              style: TextStyle(
                                  color: TColor.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700),
                            ),
                            Container(
                              width: media.width * 0.1,
                              height: 1,
                              color: TColor.white,
                            ),
                            SizedBox(
                              height: media.width * 0.02,
                            ),
                            Text(
                              gObj["subtitle"].toString(),
                              textAlign: TextAlign.center,
                              style:
                                  TextStyle(color: TColor.white, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
              carouselController: buttonCarouselController,
              options: CarouselOptions(
                autoPlay: false,
                enlargeCenterPage: true,
                onPageChanged: (i, _) => _page = i,
                viewportFraction: 0.7,
                aspectRatio: 0.74,
                initialPage: 0,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            width: media.width,
            child: Column(
              children: [
                SizedBox(
                  height: media.width * 0.05,
                ),
                Text(
                  context.l10n.kitAuthGoalQ,
                  style: TextStyle(
                      color: TColor.black,
                      fontSize: 20,
                      fontWeight: FontWeight.w700),
                ),
                Text(
                  context.l10n.kitAuthGoalHelp,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TColor.gray, fontSize: 12),
                ),
                const Spacer(),
                SizedBox(
                  height: media.width * 0.05,
                ),
                RoundButton(
                    title: context.l10n.kitAuthConfirm,
                    onPressed: () async {
                      await ProfileStore.save(ProfileStore.profile.value.copyWith(goal: _goalKeys[_page]));
                      if (!context.mounted) return;
                      // Hồ sơ đã đủ -> AuthGate đổi màn gốc sang trang chủ; hiện màn chào ở trên.
                      Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const WelcomeView()), (r) => r.isFirst);
                    }),
              ],
            ),
          )
        ],
      )),
    );
  }
}
