import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/locale_mode.dart';
import '../../core/theme_mode.dart';

/// Chọn giao diện: hệ thống / sáng / tối.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: themeMode,
        builder: (_, mode, _) => PopupMenuButton<ThemeMode>(
          tooltip: context.l10n.themeTooltip,
          icon: Icon(switch (mode) {
            ThemeMode.light => LucideIcons.sun,
            ThemeMode.dark => LucideIcons.moon,
            ThemeMode.system => LucideIcons.sunMoon,
          }),
          initialValue: mode,
          onSelected: setThemeMode,
          itemBuilder: (_) => [
            PopupMenuItem(value: ThemeMode.system, child: Text(context.l10n.themeSystem)),
            PopupMenuItem(value: ThemeMode.light, child: Text(context.l10n.themeLight)),
            PopupMenuItem(value: ThemeMode.dark, child: Text(context.l10n.themeDark)),
          ],
        ),
      );
}

/// Chọn ngôn ngữ: hệ thống / Tiếng Việt / English.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale?>(
        valueListenable: localeMode,
        builder: (_, loc, _) => PopupMenuButton<String>(
          tooltip: context.l10n.languageTooltip,
          icon: const Icon(LucideIcons.languages),
          initialValue: loc?.languageCode ?? 'system', // PopupMenu bỏ qua value null nên dùng chuỗi
          onSelected: (v) => setLocaleMode(v == 'system' ? null : Locale(v)),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'system', child: Text(context.l10n.languageSystem)),
            PopupMenuItem(value: 'vi', child: Text(context.l10n.languageVi)),
            PopupMenuItem(value: 'en', child: Text(context.l10n.languageEn)),
          ],
        ),
      );
}
