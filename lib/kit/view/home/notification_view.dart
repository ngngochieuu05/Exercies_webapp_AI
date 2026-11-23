import 'package:material_ui/material_ui.dart';

import '../../../core/locale_mode.dart';
import '../../common/colo_extension.dart';
import '../../common_widget/notification_row.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  List get notificationArr {
    final l = context.l10n;
    return [
    {"image": "assets/kit/img/Workout1.png", "title": l.kitNotif1, "time": l.kitNotif1Time},
    {"image": "assets/kit/img/Workout2.png", "title": l.kitNotif2, "time": l.kitNotifHoursAgo},
    {"image": "assets/kit/img/Workout3.png", "title": l.kitNotif3, "time": l.kitNotifHoursAgo},
    {"image": "assets/kit/img/Workout1.png", "title": l.kitNotif4, "time": l.kitNotif4Time},
    {"image": "assets/kit/img/Workout2.png", "title": l.kitNotif1, "time": l.kitNotifApr8},
    {"image": "assets/kit/img/Workout3.png", "title": l.kitNotif6, "time": l.kitNotifApr8},
  ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.white,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: TColor.lightGray,
                borderRadius: BorderRadius.circular(10)),
            child: Image.asset(
              "assets/kit/img/black_btn.png",
              width: 15,
              height: 15,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          context.l10n.kitNotifTitle,
          style: TextStyle(
              color: TColor.black, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          InkWell(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: TColor.lightGray,
                  borderRadius: BorderRadius.circular(10)),
              child: Image.asset(
                "assets/kit/img/more_btn.png",
                width: 12,
                height: 12,
                fit: BoxFit.contain,
              ),
            ),
          )
        ],
      ),
      backgroundColor: TColor.white,
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
        itemBuilder: ((context, index) {
          var nObj = notificationArr[index] as Map? ?? {};
          return NotificationRow(nObj: nObj);
      }), separatorBuilder: (context, index){
        return Divider(color: TColor.gray.withOpacity(0.5), height: 1, );
      }, itemCount: notificationArr.length),
    );
  }
}
