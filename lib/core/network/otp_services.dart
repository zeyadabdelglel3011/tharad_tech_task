import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class OtpService {
  final Dio _dio;
  static const String _baseUrl = 'https://flutter.tharadtech.com/api/';

  OtpService() : _dio = Dio(BaseOptions(baseUrl: _baseUrl, headers: {'Accept': 'application/json'}));

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      final response = await _dio.get('otp', queryParameters: {
        'email': email,
        'otp': otp,
      });
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      debugPrint("❌ OtpService verifyOtp error: ${e.response?.data}");
      return {"status": "fail", "message": e.response?.data['message'] ?? "خطأ في التحقق"};
    } catch (e) {
      debugPrint("❌ OtpService verifyOtp unknown error: $e");
      return {"status": "fail", "message": "حدث خطأ غير متوقع"};
    }
  }

  Future<Map<String, dynamic>> resendOtp(String email) async {
    try {
      final response = await _dio.get('resend-otp', queryParameters: {
        'email': email,
      });
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      debugPrint("❌ OtpService resendOtp error: ${e.response?.data}");
      return {"status": "fail", "message": e.response?.data['message'] ?? "خطأ في الإرسال"};
    } catch (e) {
      debugPrint("❌ OtpService resendOtp unknown error: $e");
      return {"status": "fail", "message": "حدث خطأ غير متوقع"};
    }
  }
}