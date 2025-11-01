import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _kUseOnlineAI = 'use_online_ai';

  static Future<bool> getUseOnlineAI() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kUseOnlineAI) ?? false; // default OFF
  }

  static Future<void> setUseOnlineAI(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kUseOnlineAI, value);
  }
}

