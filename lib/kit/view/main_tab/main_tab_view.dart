import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:exercies_app_vlm/kit/common_widget/tab_button.dart';
import 'package:exercies_app_vlm/kit/view/home/blank_view.dart';
import 'package:exercies_app_vlm/kit/view/main_tab/select_view.dart';
import 'package:material_ui/material_ui.dart';

import '../home/home_view.dart';
import '../photo_progress/photo_progress_view.dart';
import '../profile/profile_view.dart';
import '../workout_tracker/workout_tracker_view.dart';

class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  @override
  State<MainTabView> createState() => _MainTabViewState();
}

class _MainTabViewState extends State<MainTabView> {
  int selectTab = 0;
  final PageStorageBucket pageBucket = PageStorageBucket(); 
  Widget currentTab = const HomeView();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TColor.white,
      body: PageStorage(bucket: pageBucket, child: currentTab),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
                color: TColor.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 16,
                      offset: Offset(0, 4))
                ]),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TabButton(
                    icon: "assets/kit/img/home_tab.png",
                    selectIcon: "assets/kit/img/home_tab_select.png",
                    label: context.l10n.kitTabHome,
                    isActive: selectTab == 0,
                    onTap: () => setState(() {
                          selectTab = 0;
                          currentTab = const HomeView();
                        })),
                TabButton(
                    icon: "assets/kit/img/activity_tab.png",
                    selectIcon: "assets/kit/img/activity_tab_select.png",
                    label: context.l10n.kitTabActivity,
                    isActive: selectTab == 1,
                    onTap: () => setState(() {
                          selectTab = 1;
                          currentTab = const SelectView();
                        })),
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {},
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                        gradient: LinearGradient(colors: TColor.secondaryG),
                        borderRadius: BorderRadius.circular(24)),
                    child: Icon(Icons.search, color: TColor.white, size: 26),
                  ),
                ),
                TabButton(
                    icon: "assets/kit/img/camera_tab.png",
                    selectIcon: "assets/kit/img/camera_tab_select.png",
                    label: context.l10n.kitTabPhoto,
                    isActive: selectTab == 2,
                    onTap: () => setState(() {
                          selectTab = 2;
                          currentTab = const PhotoProgressView();
                        })),
                TabButton(
                    icon: "assets/kit/img/profile_tab.png",
                    selectIcon: "assets/kit/img/profile_tab_select.png",
                    label: context.l10n.kitTabProfile,
                    isActive: selectTab == 3,
                    onTap: () => setState(() {
                          selectTab = 3;
                          currentTab = const ProfileView();
                        })),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
