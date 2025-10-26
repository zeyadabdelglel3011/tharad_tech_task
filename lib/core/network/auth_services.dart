import 'package:dio/dio.dart';

class AuthServices {
  final Dio _dio;
  static const String _baseUrl = 'https://flutter.tharadtech.com/api/';

  AuthServices() : _dio = Dio(BaseOptions(baseUrl: _baseUrl, headers: {'Accept': 'application/json'}));

  Future<Response> login(String email, String password) async {
    return await _dio.post(
      'auth/login',
      data: FormData.fromMap({
        'email': email,
        'password': password,
      }),
    );
  }

  Future<Response> register(Map<String, dynamic> data) async {
    return await _dio.post('auth/register', data: FormData.fromMap(data));
  }
}