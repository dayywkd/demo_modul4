import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static const _key = 'isDarkTheme';
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static bool isDark() {
    return _prefs?.getBool(_key) ?? false;
  }

  static Future<void> setDark(bool value) async {
    await _prefs?.setBool(_key, value);
  }
}
