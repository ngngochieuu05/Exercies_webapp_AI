import 'package:exercies_app_vlm/core/locale_mode.dart';
import 'package:exercies_app_vlm/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// MaterialApp có localization delegates; [lang] cũng đặt ngôn ngữ toàn cục cho getter dữ liệu.
Widget testApp({required Widget home, ThemeData? theme, String lang = 'vi', double? textScale}) {
  localeMode.value = Locale(lang);
  return MaterialApp(
    theme: theme,
    builder: textScale == null
        ? null
        : (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
    locale: Locale(lang),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    home: home,
  );
}
