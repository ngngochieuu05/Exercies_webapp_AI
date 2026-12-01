import 'package:material_ui/material_ui.dart';

import '../core/locale_mode.dart';
import '../core/theme_mode.dart';
import '../l10n/app_localizations.dart';
import 'common/colo_extension.dart';
import '../data/session.dart';
import 'view/login/complete_profile_view.dart';
import 'view/login/signup_view.dart';
import 'view/personal_plan/personal_plan_view.dart';
import 'view/main_tab/main_tab_view.dart';
import 'view/on_boarding/started_view.dart';

/// Chạy kit trong MaterialApp riêng với theme gốc của repo mẫu (theme app chính làm hỏng ô nhập, màu nền...).
/// Ngôn ngữ lấy từ MaterialApp ngoài (đổi trong Profile > Language), nên context.l10n dùng được trong toàn bộ kit.
/// Giao diện sáng/tối theo [themeMode]: màu TColor đọc cờ TColor.dark nên mỗi lần đổi phải dựng lại toàn bộ cây widget.
class KitApp extends StatefulWidget {
  const KitApp({super.key});

  @override
  State<KitApp> createState() => _KitAppState();
}

class _KitAppState extends State<KitApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    themeMode.addListener(_rebuildAll);
  }

  @override
  void dispose() {
    themeMode.removeListener(_rebuildAll);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _rebuildAll();

  // Màn hình dựng sẵn không phụ thuộc Theme nên không tự build lại; đánh dấu bẩn cả cây (cờ dark đặt lại trong build bên dưới).
  void _rebuildAll() {
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    if (mounted) (context as Element).visitChildren(mark);
    if (mounted) setState(() {});
  }

  static ThemeData _theme(bool dark) {
    final base = ThemeData(brightness: dark ? Brightness.dark : Brightness.light, primaryColor: TColor.primaryColor1, fontFamily: "Poppins");
    if (!dark) {
      // Mặc định của Material 3 là nền tím nhạt cho menu, hộp thoại, bộ chọn: ép về trắng để khớp giao diện kit.
      const fill = Color(0xffF7F8F8);
      return base.copyWith(
        colorScheme: base.colorScheme.copyWith(
          primary: TColor.primaryColor1,
          secondary: TColor.secondaryColor1,
          surface: Colors.white,
          surfaceTint: Colors.transparent,
          surfaceContainerHighest: fill,
          surfaceContainerHigh: Colors.white,
          surfaceContainer: Colors.white,
        ),
        canvasColor: Colors.white,
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: const Color(0xff4B5BB5)),
        ),
        popupMenuTheme: PopupMenuThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        dialogTheme: const DialogThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
        bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
        datePickerTheme: const DatePickerThemeData(backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
        timePickerTheme: const TimePickerThemeData(backgroundColor: Colors.white),
        dropdownMenuTheme: const DropdownMenuThemeData(menuStyle: MenuStyle(backgroundColor: WidgetStatePropertyAll(Colors.white))),
      );
    }
    final surface = const Color(0xff141218);
    final fill = const Color(0xff211F26);
    return base.copyWith(
      colorScheme: ColorScheme.dark(
        primary: TColor.primaryColor1,
        secondary: TColor.secondaryColor1,
        surface: surface,
        surfaceContainerHighest: fill,
        surfaceContainerHigh: fill,
        surfaceContainer: fill,
        onSurface: const Color(0xffF2F2F4),
      ),
      scaffoldBackgroundColor: surface,
      canvasColor: surface,
      cardColor: fill,
      dividerColor: Colors.white24,
      appBarTheme: AppBarTheme(backgroundColor: surface, foregroundColor: const Color(0xffF2F2F4), surfaceTintColor: Colors.transparent),
      dialogTheme: DialogThemeData(backgroundColor: fill, surfaceTintColor: Colors.transparent),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: fill, surfaceTintColor: Colors.transparent),
      popupMenuTheme: PopupMenuThemeData(color: fill, surfaceTintColor: Colors.transparent),
      dropdownMenuTheme: DropdownMenuThemeData(menuStyle: MenuStyle(backgroundColor: WidgetStatePropertyAll(fill))),
      timePickerTheme: TimePickerThemeData(backgroundColor: fill),
      datePickerTheme: DatePickerThemeData(backgroundColor: fill, surfaceTintColor: Colors.transparent),
      snackBarTheme: SnackBarThemeData(backgroundColor: fill, contentTextStyle: const TextStyle(color: Color(0xffF2F2F4))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = themeMode.value;
    TColor.dark = mode == ThemeMode.dark ||
        (mode == ThemeMode.system && WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark);
    return MaterialApp(
      onGenerateTitle: (c) => c.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: Localizations.localeOf(context),
      supportedLocales: AppLocalizations.supportedLocales,
      // Delegates của material_ui đã gồm Cupertino (CupertinoDatePicker trong AddScheduleView cần).
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      theme: _theme(false),
      darkTheme: _theme(true),
      // themeMode đã được TColor.dark phản ánh; truyền thẳng để widget hệ thống (picker, dialog) đồng bộ.
      themeMode: mode,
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
          AppStage.needsPlan => const PersonalPlanView(onboarding: true),
          AppStage.ready => const MainTabView(),
        },
      );
}
