import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';

class ThemeController extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _presetKey = 'theme_preset';
  static const String _legacySeedKey = 'theme_seed';
  static const String _pureBlackKey = 'pure_black_dark';

  static const List<ThemePreset> presets = ThemePreset.values;
  static const List<String> presetNames = AppColors.presetNames;
  static const List<Color> seedColors = [
    Color(0xFFC96B8B),
    Color(0xFF4F8A8B),
    Color(0xFFB87A4B),
    Color(0xFF8A79C9),
    Color(0xFF6B7280),
  ];
  static const List<String> seedNames = presetNames;

  final SharedPreferences _prefs;

  ThemeController(this._prefs) {
    final savedThemeMode = _prefs.getString(_themeKey);
    if (savedThemeMode != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.toString() == savedThemeMode,
        orElse: () => ThemeMode.system,
      );
    }

    final savedPreset = _prefs.getString(_presetKey);
    if (savedPreset != null) {
      _themePreset = ThemePreset.values.firstWhere(
        (preset) => preset.name == savedPreset || preset.toString() == savedPreset,
        orElse: () => ThemePreset.sakuraMist,
      );
    } else {
      final legacyIndex = _prefs.getInt(_legacySeedKey) ?? 0;
      final safeIndex = legacyIndex.clamp(0, ThemePreset.values.length - 1) as int;
      _themePreset = ThemePreset.values[safeIndex];
    }
    _pureBlackDark = _prefs.getBool(_pureBlackKey) ?? false;
  }

  ThemeMode _themeMode = ThemeMode.system;
  ThemePreset _themePreset = ThemePreset.sakuraMist;
  bool _pureBlackDark = false;

  ThemeMode get themeMode => _themeMode;
  ThemePreset get themePreset => _themePreset;
  int get presetIndex => _themePreset.index;
  String get presetName => presetNames[_themePreset.index];
  bool get pureBlackDark => _pureBlackDark;

  int get seedIndex => presetIndex;
  Color get seedColor => AppColors.paletteFor(_themePreset).primary;
  String get seedName => presetName;

  Future<void> setThemePreset(ThemePreset preset) async {
    if (_themePreset == preset) return;
    _themePreset = preset;
    notifyListeners();
    await _prefs.setString(_presetKey, preset.name);
    await _prefs.setInt(_legacySeedKey, preset.index);
  }

  Future<void> setThemePresetIndex(int index) async {
    if (index < 0 || index >= presets.length) return;
    await setThemePreset(presets[index]);
  }

  Future<void> setThemeSeed(int index) => setThemePresetIndex(index);

  Future<void> setPureBlackDark(bool enabled) async {
    if (_pureBlackDark == enabled) return;
    _pureBlackDark = enabled;
    notifyListeners();
    await _prefs.setBool(_pureBlackKey, enabled);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_themeKey, mode.toString());
  }

  Future<void> toggleThemeMode() async {
    final modes = ThemeMode.values;
    final currentIndex = modes.indexOf(_themeMode);
    await setThemeMode(modes[(currentIndex + 1) % modes.length]);
  }
}
