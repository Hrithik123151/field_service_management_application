import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../models/login_response.dart';


class AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSource(this.dio);

  // Login API
  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.login,
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 120,
        },
      );

      return LoginResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw Exception(
          'Invalid username or password',
        );
      }

      throw Exception(
        e.message ?? 'Something went wrong',
      );
    }
  }

  // Validate token
  Future<bool> validateToken(String token) async {
    try {
      final response = await dio.get(
        ApiConstants.currentUser,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      return response.statusCode == 200;
    } on DioException {
      return false;
    }
  }

  // Get current logged-in user
  Future<LoginResponse?> getCurrentUser(
      String token,
      ) async {
    try {
      final response = await dio.get(
        ApiConstants.currentUser,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return LoginResponse.fromJson(
          response.data,
        );
      }

      return null;
    } on DioException catch (e) {
      print(
        'Get Current User Error: ${e.response?.data}',
      );

      return null;
    } catch (e) {
      print(
        'Get Current User Error: $e',
      );

      return null;
    }
  }
}