import 'package:dio/dio.dart';

class OtpService {
  final Dio _dio = Dio(BaseOptions(baseUrl: "https://flutter.tharadtech.com/api/"));

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final url = "otp?email=$email&otp=$otp";
    final response = await _dio.get(url);
    return response.data;
  }

  Future<Map<String, dynamic>> resendOtp(String email) async {
    final url = "otp/resend?email=$email";
    final response = await _dio.get(url);
    return response.data;
  }
}
