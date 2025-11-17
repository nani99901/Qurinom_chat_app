import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const tokenKey = 'auth_token';
  static const userIdKey = 'user_id';
  static const roleKey = 'user_role';

  static Future<void> saveAuth(String token, String userId, String role) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(tokenKey, token);
    await sp.setString(userIdKey, userId);
    await sp.setString(roleKey, role);
  }

  static Future<String?> getToken() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(tokenKey);
  }

  static Future<String?> getUserId() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(userIdKey);
  }

  static Future<String?> getRole() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(roleKey);
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(tokenKey);
    await sp.remove(userIdKey);
    await sp.remove(roleKey);
  }
}
