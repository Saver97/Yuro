import 'package:flutter/material.dart';

/// The five low-saturation palettes available to the app.
enum ThemePreset {
  sakuraMist,
  moonlightTeal,
  warmCream,
  midnightViolet,
  slateMono,
}

/// Colors shared by both brightness variants of one theme preset.
class ThemePalette {
  const ThemePalette({
    required this.primary,
    required this.lightBackground,
    required this.lightCard,
    required this.darkBackground,
  });

  final Color primary;
  final Color lightBackground;
  final Color lightCard;
  final Color darkBackground;
}

class AppColors {
  const AppColors._();

  static const Map<ThemePreset, ThemePalette> palettes = {
    ThemePreset.sakuraMist: ThemePalette(
      primary: Color(0xFFC96B8B),
      lightBackground: Color(0xFFFCF9FA),
      lightCard: Colors.white,
      darkBackground: Color(0xFF171316),
    ),
    ThemePreset.moonlightTeal: ThemePalette(
      primary: Color(0xFF4F8A8B),
      lightBackground: Color(0xFFF6F9F9),
      lightCard: Colors.white,
      darkBackground: Color(0xFF111718),
    ),
    ThemePreset.warmCream: ThemePalette(
      primary: Color(0xFFB87A4B),
      lightBackground: Color(0xFFFAF6F0),
      lightCard: Color(0xFFFFFDF9),
      darkBackground: Color(0xFF181512),
    ),
    ThemePreset.midnightViolet: ThemePalette(
      primary: Color(0xFF8A79C9),
      lightBackground: Color(0xFFF7F6FB),
      lightCard: Colors.white,
      darkBackground: Color(0xFF121119),
    ),
    ThemePreset.slateMono: ThemePalette(
      primary: Color(0xFF6B7280),
      lightBackground: Color(0xFFF7F7F8),
      lightCard: Colors.white,
      darkBackground: Color(0xFF131416),
    ),
  };

  static const List<String> presetNames = [
    '樱雾奶白',
    '海盐莫兰迪',
    '暖杏护眼',
    '静谧暗夜',
    '极简雾灰',
  ];

  static ThemePalette paletteFor(ThemePreset preset) => palettes[preset]!;

  static ColorScheme lightScheme(ThemePalette palette, {Color? seed}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed ?? palette.primary,
      brightness: Brightness.light,
    );
    return scheme.copyWith(
      primary: palette.primary,
      onPrimary: Colors.white,
      primaryContainer: palette.primary.withOpacity(0.16),
      onPrimaryContainer: palette.primary.withOpacity(0.92),
      surface: palette.lightBackground,
      surfaceContainerLowest: palette.lightBackground,
      surfaceContainerLow: palette.lightBackground,
      surfaceContainer: palette.lightCard,
      surfaceContainerHigh: palette.lightCard,
      surfaceContainerHighest: palette.lightCard,
      outline: palette.primary.withOpacity(0.28),
      outlineVariant: palette.primary.withOpacity(0.14),
    );
  }

  static ColorScheme darkScheme(
    ThemePalette palette, {
    Color? seed,
    bool pureBlackDark = false,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed ?? palette.primary,
      brightness: Brightness.dark,
    );
    final surface = pureBlackDark ? const Color(0xFF121214) : palette.darkBackground;
    return scheme.copyWith(
      primary: palette.primary,
      onPrimary: const Color(0xFF211019),
      primaryContainer: palette.primary.withOpacity(0.24),
      onPrimaryContainer: Colors.white,
      surface: surface,
      surfaceContainerLowest: pureBlackDark ? Colors.black : palette.darkBackground,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: surface,
      surfaceContainerHighest: surface,
      outline: pureBlackDark
          ? const Color(0xFF26262A)
          : palette.primary.withOpacity(0.30),
      outlineVariant: pureBlackDark
          ? const Color(0xFF26262A)
          : palette.primary.withOpacity(0.18),
    );
  }

  // Kept for callers that still need the original default schemes.
  static final ColorScheme lightColorScheme = lightScheme(palettes[ThemePreset.sakuraMist]!);
  static final ColorScheme darkColorScheme = darkScheme(palettes[ThemePreset.sakuraMist]!);
}
