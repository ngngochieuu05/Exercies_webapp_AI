import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

const _key = 'locale';

/// Ngôn ngữ người dùng chọn; null = theo hệ thống. Lưu bằng shared_preferences.
final localeMode = ValueNotifier<Locale?>(null);

/// Ngôn ngữ đang dùng: "vi" hoặc "en" (hệ thống khác vi/en -> en).
String get appLang => (localeMode.value ?? PlatformDispatcher.instance.locale).languageCode == 'vi' ? 'vi' : 'en';

Future<void> loadLocaleMode() async {
  try {
    final code = (await SharedPreferences.getInstance()).getString(_key);
    localeMode.value = (code == 'vi' || code == 'en') ? Locale(code!) : null;
  } catch (_) {} // đọc lỗi thì giữ mặc định
}

Future<void> setLocaleMode(Locale? l) async {
  localeMode.value = l;
  try {
    final p = await SharedPreferences.getInstance();
    l == null ? await p.remove(_key) : await p.setString(_key, l.languageCode);
  } catch (_) {}
}

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
