import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileViewModel extends ChangeNotifier {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://flutter.tharadtech.com/api/',
      headers: {
        'Accept': 'application/json',
      },
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  bool isLoading = true;
  bool isUpdating = false;
  String? errorMessage;

  String? name;
  String? email;
  String? image;

  ///  Fetch profile data
  Future<void> fetchProfileData({String? token}) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      token ??= await _getTokenFromStorage();
      if (token == null || token.isEmpty) {
        errorMessage = 'لا يوجد توكين مصرح به';
        debugPrint(" fetchProfileData: token is null");
        return;
      }

      final response = await _dio.get(
        'profile-details',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.data is! Map) throw Exception("تنسيق الاستجابة غير صالح");

      final data = response.data['data'] ?? response.data;
      name = data['username'] ?? data['name'] ?? 'مستخدم';
      email = data['email'] ?? 'غير محدد';
      image = data['image'];

      debugPrint("✅ Profile Loaded: $data");
    } on DioException catch (e) {
      debugPrint(" Dio Error in fetchProfileData: ${e.response?.data ?? e.message}");
      errorMessage = (e.response?.data is Map)
          ? (e.response?.data['message'] ?? 'فشل تحميل البيانات')
          : 'فشل تحميل البيانات';
    } catch (e) {
      debugPrint(" Unknown Error in fetchProfileData: $e");
      errorMessage = 'حدث خطأ أثناء تحميل البيانات';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Update profile (image, username, email, password)
  Future<bool> updateProfile({
    File? newImage,
    String? username,
    String? email,
    String? oldPassword,
    String? newPassword,
    String? confirmPassword,
  }) async {
    isUpdating = true;
    errorMessage = null;
    notifyListeners();

    try {
      final token = await _getTokenFromStorage();
      if (token == null || token.isEmpty) {
        errorMessage = 'لا يوجد توكين مصرح به';
        return false;
      }

      final formData = FormData();

      // الصورة
      if (newImage != null) {
        formData.files.add(
          MapEntry(
            'image',
            await MultipartFile.fromFile(
              newImage.path,
              filename: newImage.path.split('/').last,
            ),
          ),
        );
      }

      // أرسل فقط القيم المختلفة
      if (username != null && username.trim().isNotEmpty) {
        if (name == null || name!.trim() != username.trim()) {
          formData.fields.add(MapEntry('username', username.trim()));
        }
      }
      if (email != null && email.trim().isNotEmpty) {
        if (this.email == null || this.email!.trim() != email.trim()) {
          formData.fields.add(MapEntry('email', email.trim()));
        }
      }

      // تغيير كلمة السر: تحقق محلي ثم استخدم مفاتيح Postman
      final wantsPasswordChange =
          (oldPassword?.isNotEmpty ?? false) ||
              (newPassword?.isNotEmpty ?? false) ||
              (confirmPassword?.isNotEmpty ?? false);

      if (wantsPasswordChange) {
        if ((oldPassword?.isEmpty ?? true) ||
            (newPassword?.isEmpty ?? true) ||
            (confirmPassword?.isEmpty ?? true)) {
          errorMessage = 'يرجى ملء جميع حقول كلمة المرور.';
          return false;
        }
        if (newPassword != confirmPassword) {
          errorMessage = 'تأكيد كلمة المرور الجديدة لا يطابق.';
          return false;
        }

        // مفاتيح السيرفر:
        // password = كلمة المرور الحالية
        // new_password
        // new_password_confirmation
        formData.fields.add(MapEntry('password', oldPassword!));
        formData.fields.add(MapEntry('new_password', newPassword!));
        formData.fields.add(MapEntry('new_password_confirmation', confirmPassword!));
      }

      // استخدام POST مع _method=PUT
      formData.fields.add(const MapEntry('_method', 'PUT'));

      final response = await _dio.post(
        'Update-Profile',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          validateStatus: (s) => s != null && s < 500,
        ),
      );

      final status = response.statusCode ?? 0;
      final body = response.data;

      if (status == 200 && body is Map && body['status'] == 'success') {
        final data = (body['data'] as Map?) ?? {};
        // حدّث القيم المحلية
        if (newImage != null) image = data['image']?.toString() ?? image;
        if (username != null && username.trim().isNotEmpty) name = username.trim();
        if (email != null && email.trim().isNotEmpty) this.email = email.trim();

        errorMessage = null;
        debugPrint(" Profile Updated: $body");
        return true;
      }

      // فشل: حاول استخراج رسائل 422 أو رسالة السيرفر
      if (body is Map) {
        if (status == 422 && body['errors'] is Map) {
          errorMessage = _flattenServerErrors(body['errors'] as Map);
        } else if (body['message'] is String && (body['message'] as String).trim().isNotEmpty) {
          errorMessage = body['message'] as String;
        } else {
          errorMessage = 'فشل تحديث الحساب. حاول مجددًا.';
        }
      } else {
        errorMessage = 'فشل تحديث الحساب. حاول مجددًا.';
      }

      debugPrint("Failed to update profile: $body | Status: $status");
      return false;
    } on DioException catch (e) {
      final resp = e.response;
      if (resp != null && resp.data is Map) {
        final m = resp.data as Map;
        if (m['errors'] is Map) {
          errorMessage = _flattenServerErrors(m['errors'] as Map);
        } else if (m['message'] is String) {
          errorMessage = m['message'] as String;
        } else {
          errorMessage = 'فشل تحديث الحساب.';
        }
      } else {
        errorMessage = e.message ?? 'فشل الشبكة.';
      }
      debugPrint(" Dio Exception on update: ${e.message}");
      return false;
    } catch (e) {
      errorMessage = 'حدث خطأ غير متوقع.';
      debugPrint("Unknown Error on update: $e");
      return false;
    } finally {
      isUpdating = false;
      notifyListeners();
    }
  }

  String _flattenServerErrors(Map errors) {
    final buffer = StringBuffer();
    errors.forEach((key, val) {
      if (val is List && val.isNotEmpty) {
        for (final msg in val) {
          if (msg is String && msg.trim().isNotEmpty) {
            buffer.writeln(msg.trim());
          }
        }
      } else if (val is String && val.trim().isNotEmpty) {
        buffer.writeln(val.trim());
      }
    });
    final s = buffer.toString().trim();
    return s.isEmpty ? 'تحقق من المدخلات.' : s;
  }

  ///  Logout
  Future<bool> logout() async {
    try {
      final token = await _getTokenFromStorage();
      if (token == null || token.isEmpty) throw Exception("لا يوجد توكين مصرح به");

      final response = await _dio.delete(
        'auth/logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          validateStatus: (s) => s != null && s < 500,
        ),
      );

      debugPrint("➡ Logout response: ${response.data}");

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        await _clearToken();
        clear();
        return true;
      } else {
        // حتى لو فشل من السيرفر، امسح محلياً لتجربة أفضل
        await _clearToken();
        clear();
        return false;
      }
    } catch (e) {
      debugPrint(" Logout error: $e");
      await _clearToken();
      clear();
      return false;
    }
  }

  /// Helpers
  Future<String?> _getTokenFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('username');
    await prefs.remove('email');
    await prefs.remove('is_verified');
  }

  void clear() {
    name = null;
    email = null;
    image = null;
    errorMessage = null;
    notifyListeners();
  }
}