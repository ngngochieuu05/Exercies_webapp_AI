import 'models/session.dart';
import 'package:material_ui/material_ui.dart';

import 'core/locale_mode.dart';
import 'core/theme.dart';
import 'core/theme_mode.dart';
import 'features/notifications/push_service.dart';
import 'views/kit_app.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadThemeMode();
  await loadLocaleMode();
  await Session.init(); // nạp phiên đăng nhập + hồ sơ của user hiện tại
  runApp(const FitApp());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    PushService.init(); // khởi tạo thông báo sau khung hình đầu tiên
  });
}

class FitApp extends StatelessWidget {
  const FitApp({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale?>(
      valueListenable: localeMode,
      builder: (_, loc, _) => ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (_, mode, _) => MaterialApp(
          onGenerateTitle: (c) => c.l10n.appTitle,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: mode,
          locale: loc,
          supportedLocales: AppLocalizations.supportedLocales,
          // Delegate Material của gói material_ui, không dùng danh sách mặc định của gen-l10n (nó trỏ tới flutter/material).
          localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          localeResolutionCallback: (l, supported) =>
              supported.firstWhere((s) => s.languageCode == l?.languageCode, orElse: () => const Locale('en')),
          debugShowCheckedModeBanner: false,
          home: const KitApp())));
}
