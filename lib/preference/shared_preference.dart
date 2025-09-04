import 'package:shared_preferences/shared_preferences.dart';

class PreferenceHandler {
  static const String tokenKey = "token";
  static const String userKey = "user";

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
    print('✅ Token saved: ${token.substring(0, 20)}...');
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(tokenKey);
    print(
      '🔍 Token retrieved: ${token != null ? "${token.substring(0, 20)}..." : "null"}',
    );
    return token;
  }

  static Future<void> saveUser(String userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userKey, userJson);
    print('✅ User data saved');
  }

  static Future<String?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString(userKey);
    print('🔍 User data retrieved: ${user != null ? "exists" : "null"}');
    return user;
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    print('✅ Token removed');
  }

  static Future<void> removeUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(userKey);
    print('✅ User data removed');
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(tokenKey);
    final isLoggedIn = token != null;
    print('🔐 Login status: $isLoggedIn');
    return isLoggedIn;
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userKey);
    print('✅ All auth data cleared');
  }
}
