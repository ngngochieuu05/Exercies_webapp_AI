import 'package:flutter/cupertino.dart' show DefaultCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

import 'common/colo_extension.dart';
import 'view/main_tab/main_tab_view.dart';

/// Chạy kit trong MaterialApp riêng với theme gốc của repo mẫu (theme app chính làm hỏng ô nhập, màu nền...).
class KitApp extends StatelessWidget {
  /// Do lib/main.dart gán: mở app chức năng đầy đủ (bản cũ). Luồng đăng nhập của kit chỉ là trang trí nên vào thẳng MainTab.
  static VoidCallback? openLegacy;

  const KitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness 3 in 1',
      debugShowCheckedModeBanner: false,
      // CupertinoDatePicker (AddScheduleView...) cần CupertinoLocalizations.
      localizationsDelegates: const [DefaultCupertinoLocalizations.delegate],
      theme: ThemeData(primaryColor: TColor.primaryColor1, fontFamily: "Poppins"),
      home: const MainTabView(),
    );
  }
}
