import 'package:material_ui/material_ui.dart';

const electricLime = Color(0xFFD4FF33);
const electricCyan = Color(0xFF00E5FF);

/// Màu riêng của app, lấy qua `context.fit`.
class FitColors extends ThemeExtension<FitColors> {
  final Color card, cardAlt, border, muted, text, danger, onGradient;
  final List<Color> gradient;
  const FitColors({
    required this.card,
    required this.cardAlt,
    required this.border,
    required this.muted,
    required this.text,
    required this.danger,
    required this.onGradient,
    required this.gradient,
  });

  static const dark = FitColors(
    card: Color(0xFF18181F),
    cardAlt: Color(0xFF22222E),
    border: Color(0xFF2C2C3A),
    muted: Color(0xFF8F8F9E),
    text: Color(0xFFF5F5FA),
    danger: Color(0xFFFF5722),
    onGradient: Color(0xFF0F0F12),
    gradient: [electricLime, electricCyan],
  );
  // Chữ trên nền sáng: text 15151A, muted 5C5C6B, danger C43E10 đều >= 4.5:1 trên nền thẻ/nền trang.
  static const light = FitColors(
    card: Color(0xFFFFFFFF),
    cardAlt: Color(0xFFECEEE4),
    border: Color(0xFFD3D6C6),
    muted: Color(0xFF5C5C6B),
    text: Color(0xFF15151A),
    danger: Color(0xFFC43E10),
    onGradient: Color(0xFF0F0F12),
    gradient: [electricLime, electricCyan],
  );

  @override
  FitColors copyWith() => this;

  @override
  FitColors lerp(FitColors? other, double t) => t < 0.5 ? this : (other ?? this);
}

extension FitContext on BuildContext {
  FitColors get fit => Theme.of(this).extension<FitColors>()!;
}

ThemeData _build(FitColors f, ColorScheme cs, Color bg) {
  final accent = cs.primary;
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    brightness: cs.brightness,
    scaffoldBackgroundColor: bg,
    colorScheme: cs,
    extensions: [f],
    cardTheme: CardThemeData(
      color: f.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: f.border)),
    ),
    appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(color: f.text, fontSize: 20, fontWeight: FontWeight.w800)),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: f.card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: accent.withValues(alpha: 0.18),
      iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? accent : f.muted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
          fontSize: 12, fontWeight: FontWeight.w600, color: s.contains(WidgetState.selected) ? accent : f.muted)),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: f.cardAlt,
      hintStyle: TextStyle(color: f.muted),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: accent, width: 1.2)),
    ),
    snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: f.cardAlt,
        contentTextStyle: TextStyle(color: f.text)),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
  );
}

final darkTheme = _build(
  FitColors.dark,
  const ColorScheme.dark(
    primary: electricLime,
    secondary: electricCyan,
    tertiary: Color(0xFFFF5722),
    surface: Color(0xFF18181F),
    surfaceContainerHighest: Color(0xFF22222E),
    onPrimary: Color(0xFF0F0F12),
    onSecondary: Color(0xFF0F0F12),
    onTertiary: Color(0xFFF5F5FA),
    onSurface: Color(0xFFF5F5FA),
    onSurfaceVariant: Color(0xFF8F8F9E),
    outline: Color(0xFF2C2C3A),
    outlineVariant: Color(0xFF2C2C3A),
  ),
  const Color(0xFF0F0F12),
);

// Light: primary là olive đậm (chữ/viền nhấn đọc được); lime thật chỉ dùng làm nền cùng chữ tối.
final lightTheme = _build(
  FitColors.light,
  const ColorScheme.light(
    primary: Color(0xFF4A5E00),
    secondary: Color(0xFF00677A),
    tertiary: Color(0xFFC43E10),
    surface: Color(0xFFFFFFFF),
    surfaceContainerHighest: Color(0xFFECEEE4),
    onPrimary: Color(0xFFFFFFFF),
    onSecondary: Color(0xFFFFFFFF),
    onTertiary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF15151A),
    onSurfaceVariant: Color(0xFF5C5C6B),
    outline: Color(0xFFD3D6C6),
    outlineVariant: Color(0xFFD3D6C6),
  ),
  const Color(0xFFF6F7F1),
);

/// Viết hoa chữ cái đầu (replaceFirstChar uppercase của Kotlin).
String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
