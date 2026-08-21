import '../../core/storage/secure_storage_service.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/login_response.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  @override
  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    final result = await remoteDataSource.login(
      username: username,
      password: password,
    );

    await secureStorage.saveToken(
      result.accessToken,
    );

    return result;
  }

  @override
  Future<bool> validateToken(String token) async {
    return await remoteDataSource.validateToken(token);
  }

  @override
  Future<void> logout() async {
    await secureStorage.deleteToken();
  }

  @override
  Future<LoginResponse?> getCurrentUser(
      String token,
      ) async {
    return await remoteDataSource.getCurrentUser(
      token,
    );
  }
}