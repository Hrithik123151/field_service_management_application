import '../../data/models/login_response.dart';

abstract class AuthRepository {
  Future<LoginResponse> login({
    required String username,
    required String password,
  });

  Future<bool> validateToken(String token);
  Future<LoginResponse?> getCurrentUser(String token);
  Future<void> logout();
}