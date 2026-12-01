import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/kit/common/colo_extension.dart';
import 'package:exercies_app_vlm/kit/common_widget/tab_button.dart';
import 'package:exercies_app_vlm/kit/view/main_tab/select_view.dart';
import 'package:material_ui/material_ui.dart';

import '../home/home_view.dart';
import '../photo_progress/photo_progress_view.dart';
import '../profile/profile_view.dart';

class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  @override
  State<MainTabView> createState() => _MainTabViewState();
}

class _MainTabViewState extends State<MainTabView> {
  int selectTab = 0;
  final PageStorageBucket pageBucket = PageStorageBucket();
  final List<Widget> _tabs = const [HomeView(), SelectView(), PhotoProgressView(), ProfileView()];
  final List<bool> _opened = [true, false, false, false];

  void _selectTab(int index) {
    if (index == selectTab) return;
    setState(() {
      _opened[index] = true;
      selectTab = index;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TColor.white,
      body: PageStorage(
        bucket: pageBucket,
        child: IndexedStack(
          index: selectTab,
          children: [
            for (var index = 0; index < _tabs.length; index++)
              TickerMode(
                enabled: index == selectTab,
                child: _opened[index] ? _tabs[index] : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
                color: TColor.card,
                borderRadius: BorderRadius.circular(32),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 16,
                      offset: Offset(0, 4))
                ]),
            child: Row(
              children: [
                Expanded(
                  flex: selectTab == 0 ? 3 : 1,
                  child: TabButton(
                    icon: "assets/kit/img/home_tab.png",
                    selectIcon: "assets/kit/img/home_tab_select.png",
                    label: context.l10n.kitTabHome,
                    isActive: selectTab == 0,
                    onTap: () => _selectTab(0),
                  ),
                ),
                Expanded(
                  flex: selectTab == 1 ? 3 : 1,
                  child: TabButton(
                    icon: "assets/kit/img/activity_tab.png",
                    selectIcon: "assets/kit/img/activity_tab_select.png",
                    label: context.l10n.kitTabActivity,
                    isActive: selectTab == 1,
                    onTap: () => _selectTab(1),
                  ),
                ),
                SizedBox(
                  width: 40,
                  height: 48,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {},
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: TColor.secondaryG),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(Icons.search, color: Colors.white, size: 26),
                    ),
                  ),
                ),
                Expanded(
                  flex: selectTab == 2 ? 3 : 1,
                  child: TabButton(
                    icon: "assets/kit/img/camera_tab.png",
                    selectIcon: "assets/kit/img/camera_tab_select.png",
                    label: context.l10n.kitTabPhoto,
                    isActive: selectTab == 2,
                    onTap: () => _selectTab(2),
                  ),
                ),
                Expanded(
                  flex: selectTab == 3 ? 3 : 1,
                  child: TabButton(
                    icon: "assets/kit/img/profile_tab.png",
                    selectIcon: "assets/kit/img/profile_tab_select.png",
                    label: context.l10n.kitTabProfile,
                    isActive: selectTab == 3,
                    onTap: () => _selectTab(3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
