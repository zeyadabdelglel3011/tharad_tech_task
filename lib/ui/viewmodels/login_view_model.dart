import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/user.dart';
import '../../data/repo/auth_repo.dart';



class LoginViewModel extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  bool isLoading = false;

  Future<Map<String, dynamic>> login(String email, String password) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await _repo.login(email, password);
      debugPrint(" Status Code: ${response.statusCode}");
      debugPrint(" Response Data: ${jsonEncode(response.data)}");

      final data = response.data;

      if (response.statusCode == 200 || response.statusCode == 403) {
        if (data["status"] == "success") {
          final user = User.fromJson(data["data"]);
          await _saveUserData(user.token, user.username, user.email);
        }
        return {"success": true, "data": data};
      }
    } on DioException catch (e) {
      debugPrint("DioError (Login): ${e.response?.data}");
      return {
        "success": false,
        "message": e.response?.data["message"] ?? "فشل الاتصال بالسيرفر"
      };
    } catch (e) {
      debugPrint(" Unexpected error: $e");
      return {"success": false, "message": "حدث خطأ غير متوقع"};
    } finally {
      isLoading = false;
      notifyListeners();
    }

    return {"success": false, "message": "فشل تسجيل الدخول"};
  }

  Future<void> _saveUserData(String token, String? username, String? email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", token);
    if (username != null) await prefs.setString("username", username);
    if (email != null) await prefs.setString("email", email);
    debugPrint(" User saved to SharedPreferences");
  }
}