import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'core/locale_mode.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'core/theme_mode.dart';
import 'features/coach/coach_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/exercises/exercise_list_screen.dart';
import 'features/notifications/push_service.dart';
import 'kit/kit_app.dart';
import 'features/schedule/schedule_screen.dart';
import 'ui/floating_nav_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadThemeMode();
  await loadLocaleMode();
  KitApp.openLegacy = () => _rootNav.currentState?.push(MaterialPageRoute(builder: (_) => const MainScreen()));
  runApp(const FitApp());
  PushService.init(); // không chặn khởi động; tự bỏ qua nếu chưa cấu hình Firebase
}

final _rootNav = GlobalKey<NavigatorState>();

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
          navigatorKey: _rootNav,
          debugShowCheckedModeBanner: false,
          home: const KitApp())));
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    PushService.tapped.addListener(_onTap);
  }

  @override
  void dispose() {
    PushService.tapped.removeListener(_onTap);
    super.dispose();
  }

  void _onTap() => setState(() => tab = 0);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
        body: IndexedStack(index: tab, children: [
          const ExerciseListScreen(),
          const ScheduleScreen(),
          const CoachScreen(),
          const DashboardScreen(),
        ]),
        bottomNavigationBar: FloatingNavBar(
          selectedIndex: tab,
          onSelected: (i) => setState(() => tab = i),
          items: [
            FloatingNavItem(LucideIcons.dumbbell, l.tabExercises),
            FloatingNavItem(LucideIcons.calendarDays, l.tabSchedule),
            FloatingNavItem(LucideIcons.heartPulse, l.tabCoach),
            FloatingNavItem(LucideIcons.activity, l.tabStats),
          ],
        ),
      );
  }
}
