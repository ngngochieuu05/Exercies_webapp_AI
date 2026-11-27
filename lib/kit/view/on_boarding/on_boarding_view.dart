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
  int selectPage = 0;
  PageController controller = PageController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    controller.addListener(() {
        selectPage = controller.page?.round() ?? 0;

      setState(() {
        
      });
    });
  }

  List get pageArr => [
    {
      "title": context.l10n.kitOnbTitle1,
      "subtitle":
          context.l10n.kitOnbSub1,
      "image": "assets/kit/img/on_1.png"
    },
    {
      "title": context.l10n.kitOnbTitle2,
      "subtitle":
          context.l10n.kitOnbSub2,
      "image": "assets/kit/img/on_2.png"
    },
    {
      "title": context.l10n.kitOnbTitle3,
      "subtitle":
          context.l10n.kitOnbSub3,
      "image": "assets/kit/img/on_3.png"
    },
    {
      "title": context.l10n.kitOnbTitle4,
      "subtitle":
          context.l10n.kitOnbSub4,
      "image": "assets/kit/img/on_4.png"
    },
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: TColor.white,
      body: Stack(
        alignment: Alignment.bottomRight,
        children: [
          PageView.builder(
              controller: controller,
              itemCount: pageArr.length,
              itemBuilder: (context, index) {
                var pObj = pageArr[index] as Map? ?? {};
                return OnBoardingPage(pObj: pObj) ;
              }),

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
                    value: (selectPage + 1) / 4 ,
                    strokeWidth: 2,
                  ),
                ),

                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(color: TColor.primaryColor1, borderRadius: BorderRadius.circular(35)),
                  child: IconButton(icon: Icon( Icons.navigate_next, color: Colors.white, ), onPressed: (){
          
                      if(selectPage < 3) {
          
                         selectPage = selectPage + 1;

                        controller.animateToPage(selectPage, duration: const Duration(milliseconds: 600), curve: Curves.bounceInOut);
                        
                        // controller.jumpToPage(selectPage);
                        
                          setState(() {
                            
                          });
          
                      }else{
                        // Open Welcome Screen
                        // Xong phần giới thiệu: AuthGate chuyển màn gốc sang Đăng ký.
                        Session.finishIntro().then((_) {
                          if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                        });
                      }
                      
                  },),
                ),

                
              ],
            ),
          )
        ],
      ),
    );
  }
}
