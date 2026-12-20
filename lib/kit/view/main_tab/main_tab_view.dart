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

class _MainTabViewState extends State<MainTabView> with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _entranceOpacity;
  late final Animation<Offset> _entranceSlide;
  int selectTab = 0;
  int _transitionToken = 0;
  bool _tabVisible = true;
  final PageStorageBucket pageBucket = PageStorageBucket();
  final List<Widget> _tabs = const [HomeView(), SelectView(), PhotoProgressView(), ProfileView()];
  final List<bool> _opened = [true, false, false, false];

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    final curved = CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic);
    _entranceOpacity = curved;
    _entranceSlide = Tween<Offset>(begin: const Offset(0, .025), end: Offset.zero).animate(curved);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _entranceController.forward();
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == selectTab) return;
    final token = ++_transitionToken;
    setState(() {
      _opened[index] = true;
      selectTab = index;
      _tabVisible = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && token == _transitionToken) setState(() => _tabVisible = true);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TColor.white,
      body: FadeTransition(
        opacity: _entranceOpacity,
        child: SlideTransition(
          position: _entranceSlide,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            offset: _tabVisible ? Offset.zero : const Offset(.035, 0),
            child: PageStorage(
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
          ),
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final unit = (constraints.maxWidth - 40) / 6;
                return Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: unit * (selectTab == 0 ? 3 : 1),
                  child: TabButton(
                    icon: "assets/kit/img/home_tab.png",
                    selectIcon: "assets/kit/img/home_tab_select.png",
                    label: context.l10n.kitTabHome,
                    isActive: selectTab == 0,
                    onTap: () => _selectTab(0),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: unit * (selectTab == 1 ? 3 : 1),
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
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: unit * (selectTab == 2 ? 3 : 1),
                  child: TabButton(
                    icon: "assets/kit/img/camera_tab.png",
                    selectIcon: "assets/kit/img/camera_tab_select.png",
                    label: context.l10n.kitTabPhoto,
                    isActive: selectTab == 2,
                    onTap: () => _selectTab(2),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: unit * (selectTab == 3 ? 3 : 1),
                  child: TabButton(
                    icon: "assets/kit/img/profile_tab.png",
                    selectIcon: "assets/kit/img/profile_tab_select.png",
                    label: context.l10n.kitTabProfile,
                    isActive: selectTab == 3,
                    onTap: () => _selectTab(3),
                  ),
                ),
              ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
