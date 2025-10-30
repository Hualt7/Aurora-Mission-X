import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  static const _kSfx = 'enable_sfx';
  static const _kHaptics = 'enable_haptics';

  static bool enableSfx = true;
  static bool enableHaptics = true;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    enableSfx = prefs.getBool(_kSfx) ?? true;
    enableHaptics = prefs.getBool(_kHaptics) ?? true;
  }

  static Future<void> setSfx(bool v) async {
    enableSfx = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSfx, v);
  }

  static Future<void> setHaptics(bool v) async {
    enableHaptics = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHaptics, v);
  }
}

