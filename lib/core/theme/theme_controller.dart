import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _seedKey = 'theme_seed';
  static const seedColors = <Color>[Color(0xFF6750A4), Color(0xFF9A4522), Color(0xFF006874), Color(0xFF795900), Color(0xFF415F91)];
  static const seedNames = <String>['紫藤', '樱桃', '海盐青', '琥珀金', '晴空蓝'];
  final SharedPreferences _prefs;

  ThemeController(this._prefs) {
    // 从持久化存储加载主题模式
    final savedThemeMode = _prefs.getString(_themeKey);
    if (savedThemeMode != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.toString() == savedThemeMode,
        orElse: () => ThemeMode.system,
      );
    }
    _seedIndex = _prefs.getInt(_seedKey) ?? 0;
    if (_seedIndex < 0 || _seedIndex >= seedColors.length) _seedIndex = 0;
  }

  ThemeMode _themeMode = ThemeMode.system;
  int _seedIndex = 0;
  
  ThemeMode get themeMode => _themeMode;
  int get seedIndex => _seedIndex;
  Color get seedColor => seedColors[_seedIndex];
  String get seedName => seedNames[_seedIndex];

  Future<void> setThemeSeed(int index) async {
    if (index < 0 || index >= seedColors.length || index == _seedIndex) return;
    _seedIndex = index;
    notifyListeners();
    await _prefs.setInt(_seedKey, index);
  }

  // 切换主题模式
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    
    _themeMode = mode;
    notifyListeners();
    
    // 保存到持久化存储
    await _prefs.setString(_themeKey, mode.toString());
  }

  // 切换到下一个主题模式
  Future<void> toggleThemeMode() async {
    final modes = ThemeMode.values;
    final currentIndex = modes.indexOf(_themeMode);
    final nextIndex = (currentIndex + 1) % modes.length;
    await setThemeMode(modes[nextIndex]);
  }
}

