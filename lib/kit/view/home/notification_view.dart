import 'package:material_ui/material_ui.dart';

import '../../../core/locale_mode.dart';
import '../../../data/api_service.dart';
import '../../../data/notification_item.dart';
import '../../../data/workout_log.dart' show agoText;
import '../../common/colo_extension.dart';
import '../../common_widget/notification_row.dart';

class NotificationView extends StatefulWidget {
  final Future<List<NotificationItem>> Function()? loadItems;
  const NotificationView({super.key, this.loadItems});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  List<NotificationItem>? _items; // null = đang tải

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<NotificationItem> r = [];
    try {
      r = await (widget.loadItems ?? ApiService.getNotifications)();
    } catch (_) {} // 404/mạng lỗi -> trạng thái trống
    if (mounted) setState(() => _items = r);
  }

  List get notificationArr {
    final now = DateTime.now();
    return [
      for (final n in _items ?? <NotificationItem>[])
        {
          "image": "assets/kit/img/Workout1.png",
          "title": n.title.isEmpty ? n.body : n.title,
          "time": n.sentAt == null ? '' : agoText(context.l10n, n.sentAt!, now),
        }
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
      body: _items == null
          ? const Center(child: CircularProgressIndicator())
          : _items!.isEmpty
              ? Center(child: Text(context.l10n.actNoNotif, style: TextStyle(color: TColor.gray)))
              : ListView.separated(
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
