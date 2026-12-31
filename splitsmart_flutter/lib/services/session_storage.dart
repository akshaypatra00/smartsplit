import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Persists the signed-in user across app restarts using SharedPreferences.
class SessionStorage {
  static const _kId = 'splitsmart_user_id';
  static const _kName = 'splitsmart_user_name';
  static const _kEmail = 'splitsmart_user_email';
  static const _kDarkMode = 'splitsmart_dark_mode';

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDark);
  }

  static Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kDarkMode) ?? false;
  }

  static Future<void> saveUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kId, user.id);
    await prefs.setString(_kName, user.name);
    await prefs.setString(_kEmail, user.email);
  }

  static Future<AppUser?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_kId);
    final name = prefs.getString(_kName);
    final email = prefs.getString(_kEmail);
    if (id == null || name == null || email == null) return null;
    return AppUser(id: id, name: name, email: email);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kId);
    await prefs.remove(_kName);
    await prefs.remove(_kEmail);
  }
}
