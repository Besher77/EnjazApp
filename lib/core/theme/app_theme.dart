import 'package:flutter/material.dart';

/// Light / dark themes with crisp surfaces and strong accent contrast.
abstract final class AppTheme {
  /// فيروزي — هوية رئيسية واضحة ومريحة للقراءة.
  static const Color primarySeed = Color(0xFF0D9488);
  /// كهرماني — لون ثانوي للتباين والتمييز.
  static const Color secondary = Color(0xFFF59E0B);

  /// ألوان إضافية للمخططات (دوائر، أعمدة متعددة) من نفس لوحة السمة.
  static List<Color> chartSliceColors(ColorScheme scheme) {
    Color twist(Color base, double hueDelta) {
      final hsl = HSLColor.fromColor(base);
      return hsl.withHue((hsl.hue + hueDelta) % 360.0).toColor();
    }

    return [
      scheme.primary,
      scheme.secondary,
      scheme.tertiary,
      scheme.error,
      twist(scheme.primary, 36),
      twist(scheme.secondary, -40),
    ];
  }

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.light,
      secondary: secondary,
    );
    final scheme = base.copyWith(
      surface: const Color(0xFFF6FAFA),
      surfaceContainerLowest: const Color(0xFFEEF5F4),
      surfaceContainerLow: const Color(0xFFDCE8E6),
    );
    return _base(scheme, Brightness.light);
  }

  static ThemeData dark() {
    final base = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: Brightness.dark,
      secondary: secondary,
    );
    final scheme = base.copyWith(
      surface: const Color(0xFF0C1212),
      surfaceContainerLowest: const Color(0xFF16201F),
      surfaceContainerLow: const Color(0xFF243331),
    );
    return _base(scheme, Brightness.dark);
  }

  static ThemeData _base(ColorScheme scheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            isDark ? scheme.surfaceContainerHighest.withValues(alpha: 0.35) : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.35)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          shadowColor: scheme.primary.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 1,
          shadowColor: scheme.primary.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: scheme.outline.withValues(alpha: 0.65)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: isDark ? scheme.surfaceContainerLow : scheme.surface,
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
    );
  }
}
