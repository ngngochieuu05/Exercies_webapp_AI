import 'package:material_ui/material_ui.dart';

import '../core/locale_mode.dart';
import '../l10n/app_localizations.dart';
import 'common/colo_extension.dart';
import '../data/session.dart';
import 'view/login/complete_profile_view.dart';
import 'view/login/signup_view.dart';
import 'view/main_tab/main_tab_view.dart';
import 'view/on_boarding/started_view.dart';

/// Chạy kit trong MaterialApp riêng với theme gốc của repo mẫu (theme app chính làm hỏng ô nhập, màu nền...).
/// Ngôn ngữ lấy từ MaterialApp ngoài (đổi trong Profile > Language), nên context.l10n dùng được trong toàn bộ kit.
class KitApp extends StatelessWidget {
  const KitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (c) => c.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: Localizations.localeOf(context),
      supportedLocales: AppLocalizations.supportedLocales,
      // Delegates của material_ui đã gồm Cupertino (CupertinoDatePicker trong AddScheduleView cần).
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      theme: ThemeData(primaryColor: TColor.primaryColor1, fontFamily: "Poppins"),
      home: const AuthGate(),
    );
  }
}

/// Chọn màn gốc theo trạng thái tài khoản: giới thiệu -> đăng ký/đăng nhập (hoặc khách) -> nhập hồ sơ -> trang chủ.
/// Các màn trong luồng chỉ cần đổi Session/hồ sơ rồi popUntil(isFirst) để lộ màn gốc mới.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AppStage>(
        valueListenable: Session.stage,
        builder: (context, stage, _) => switch (stage) {
          AppStage.intro => const StartedView(),
          AppStage.signedOut => const SignUpView(),
          AppStage.needsProfile => const CompleteProfileView(),
          AppStage.ready => const MainTabView(),
        },
      );
}
