import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'theme_mode';

/// Chế độ giao diện; mặc định theo hệ thống, lưu bằng shared_preferences.
final themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

Future<void> loadThemeMode() async {
  try {
    final name = (await SharedPreferences.getInstance()).getString(_key);
    themeMode.value = ThemeMode.values.firstWhere((m) => m.name == name, orElse: () => ThemeMode.system);
  } catch (_) {} // đọc lỗi thì giữ mặc định
}

Future<void> setThemeMode(ThemeMode m) async {
  themeMode.value = m;
  try {
    await (await SharedPreferences.getInstance()).setString(_key, m.name);
  } catch (_) {}
}
