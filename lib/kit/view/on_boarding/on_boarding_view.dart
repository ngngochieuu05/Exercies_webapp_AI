import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/kit/common_widget/on_boarding_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/session.dart';
import '../../common/colo_extension.dart';

class OnBoardingView extends StatefulWidget {
  const OnBoardingView({super.key});

  @override
  State<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends State<OnBoardingView> {
  static const _images = [
    'assets/kit/img/on_1.png',
    'assets/kit/img/on_2.png',
    'assets/kit/img/on_3.png',
    'assets/kit/img/on_4.png',
  ];

  final PageController _controller = PageController();
  int _selectedPage = 0;
  bool _advancing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _precacheNextPage();
    });
  }

  void _precacheNextPage() {
    final next = _selectedPage + 1;
    if (next >= _images.length) return;
    final width = (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context)).round();
    precacheImage(ResizeImage(AssetImage(_images[next]), width: width), context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Map<String, String>> get _pages => [
        {
          'title': context.l10n.kitOnbTitle1,
          'subtitle': context.l10n.kitOnbSub1,
          'image': _images[0],
        },
        {
          'title': context.l10n.kitOnbTitle2,
          'subtitle': context.l10n.kitOnbSub2,
          'image': _images[1],
        },
        {
          'title': context.l10n.kitOnbTitle3,
          'subtitle': context.l10n.kitOnbSub3,
          'image': _images[2],
        },
        {
          'title': context.l10n.kitOnbTitle4,
          'subtitle': context.l10n.kitOnbSub4,
          'image': _images[3],
        },
      ];

  Future<void> _next() async {
    if (_advancing) return;
    _advancing = true;
    try {
      if (_selectedPage < _images.length - 1) {
        await _controller.animateToPage(
          _selectedPage + 1,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        );
      } else {
        await Session.finishIntro();
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } finally {
      _advancing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    return Scaffold(
      backgroundColor: TColor.white,
      body: Stack(
        alignment: Alignment.bottomRight,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: pages.length,
            onPageChanged: (page) {
              if (_selectedPage != page) setState(() => _selectedPage = page);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _precacheNextPage();
              });
            },
            itemBuilder: (context, index) => OnBoardingPage(pObj: pages[index]),
          ),
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 70,
                  height: 70,
                  child: CircularProgressIndicator(
                    color: TColor.primaryColor1,
                    value: (_selectedPage + 1) / pages.length,
                    strokeWidth: 2,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: TColor.primaryColor1,
                    borderRadius: BorderRadius.circular(35),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.navigate_next, color: Colors.white),
                    onPressed: _next,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
