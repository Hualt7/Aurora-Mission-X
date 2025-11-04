import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  static const _kSfx = 'enable_sfx';
  static const _kHaptics = 'enable_haptics';
  static const _kGeminiApiKey = 'gemini_api_key';

  static bool enableSfx = true;
  static bool enableHaptics = true;
  static String geminiApiKey = '';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    enableSfx = prefs.getBool(_kSfx) ?? true;
    enableHaptics = prefs.getBool(_kHaptics) ?? true;
    geminiApiKey = prefs.getString(_kGeminiApiKey) ?? '';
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

  static Future<void> setGeminiApiKey(String key) async {
    geminiApiKey = key;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kGeminiApiKey, key);
  }
}

