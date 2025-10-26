// file: lib/data/repo/auth_repo.dart
import 'package:dio/dio.dart';

import '../../core/network/auth_services.dart';

class AuthRepository {
  final AuthServices _services = AuthServices();

  Future<Response> login(String email, String password) =>
      _services.login(email, password);
}