import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light({
    Color? seed,
    ThemePreset preset = ThemePreset.sakuraMist,
  }) {
    final palette = AppColors.paletteFor(preset);
    final scheme = AppColors.lightScheme(palette, seed: seed);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.lightBackground,
      splashFactory: InkSparkle.splashFactory,
      cardTheme: CardTheme(
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        color: palette.lightCard,
        surfaceTintColor: palette.primary.withOpacity(0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant.withOpacity(0.65)),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: palette.lightBackground,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.lightBackground,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withOpacity(0.55),
        thickness: 1,
      ),
    );
  }

  static ThemeData dark({
    Color? seed,
    ThemePreset preset = ThemePreset.sakuraMist,
    bool pureBlackDark = false,
  }) {
    final palette = AppColors.paletteFor(preset);
    final scheme = AppColors.darkScheme(
      palette,
      seed: seed,
      pureBlackDark: pureBlackDark,
    );
    final background = pureBlackDark ? Colors.black : palette.darkBackground;
    final cardColor = pureBlackDark ? const Color(0xFF121214) : palette.darkBackground;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      splashFactory: InkSparkle.splashFactory,
      cardTheme: CardTheme(
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        color: cardColor,
        surfaceTintColor: pureBlackDark
            ? const Color(0xFF26262A)
            : palette.primary.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: pureBlackDark
                ? const Color(0xFF26262A)
                : scheme.outlineVariant.withOpacity(0.75),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withOpacity(0.65),
        thickness: 1,
      ),
    );
  }
}
