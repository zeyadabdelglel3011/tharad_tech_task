import 'package:shared_preferences/shared_preferences.dart';

class UserStorage {
  static const _keyName = 'user_name';
  static const _keyEmail = 'user_email';
  static const _keyImage = 'user_image';
  static const _keyToken = 'user_token';

  /// حفظ بيانات المستخدم بعد التسجيل
  static Future<void> saveUser({
    required String name,
    required String email,
    required String image,
    String? token,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name);
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyImage, image);
    if (token != null) await prefs.setString(_keyToken, token);
  }

  /// استرجاع بيانات المستخدم
  static Future<Map<String, String?>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_keyName),
      'email': prefs.getString(_keyEmail),
      'image': prefs.getString(_keyImage),
      'token': prefs.getString(_keyToken),
    };
  }

  /// حذف بيانات المستخدم (عند تسجيل الخروج)
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyName);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyImage);
    await prefs.remove(_keyToken);
  }
}
