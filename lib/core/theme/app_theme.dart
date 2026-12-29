import 'package:flutter/material.dart';
import 'app_colors.dart';

/// 搴旂敤涓婚閰嶇疆
class AppTheme {
  // 绂佹瀹炰緥鍖?
  const AppTheme._();

  // 浜壊涓婚
  static ThemeData light({Color seed = const Color(0xFF6750A4)}) => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
    scaffoldBackgroundColor: const Color(0xFFF8F7FB),
    splashFactory: InkSparkle.splashFactory,
    
    // Card涓婚
    cardTheme: const CardTheme(
      elevation: 0,
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: Color(0xFFFFFFFF),
      surfaceTintColor: Color(0xFFE8DEF8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    
    // AppBar涓婚
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Color(0xFFF8F7FB),
    ),
  );

  // 鏆楄壊涓婚
  static ThemeData dark({Color seed = const Color(0xFF6750A4)}) => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
    scaffoldBackgroundColor: const Color(0xFF121016),
    splashFactory: InkSparkle.splashFactory,
    
    // Card涓婚
    cardTheme: const CardTheme(
      elevation: 0,
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      color: Color(0xFF211E24),
      surfaceTintColor: Color(0xFF4A4458),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    
    // AppBar涓婚
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Color(0xFF121016),
    ),
  );
}

