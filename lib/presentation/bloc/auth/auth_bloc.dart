import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;
  final SecureStorageService secureStorage;

  AuthBloc({
    required this.repository,
    required this.secureStorage,
  }) : super(AuthInitial()) {
    on<CheckAuthStatus>(_checkAuthStatus);
    on<LoginRequested>(_login);
    on<LogoutRequested>(_logout);
  }

  Future<void> _checkAuthStatus(
      CheckAuthStatus event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    try {
      final token = await secureStorage.getToken();

      print('CHECK TOKEN: $token');

      if (token == null || token.isEmpty) {
        emit(AuthUnauthenticated());
        return;
      }

      final user = await repository.getCurrentUser(token);

      print('CHECK USER: $user');

      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        await secureStorage.deleteToken();
        emit(AuthUnauthenticated());
      }
    } catch (e) {


      await secureStorage.deleteToken();

      emit(AuthUnauthenticated());
    }
  }
  Future<void> _login(
      LoginRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    print('========== LOGIN START ==========');

    try {

      print('Username: ${event.username}');

      final loginResponse = await repository.login(
        username: event.username,
        password: event.password,
      );

      print('2. LOGIN API SUCCESS');
      print('3. TOKEN: ${loginResponse.accessToken}');



      final user = await repository.getCurrentUser(
        loginResponse.accessToken,
      );



      if (user == null) {


        await secureStorage.deleteToken();

        emit(
          AuthError(
            'Token validation failed',
          ),
        );

        return;
      }

      print('1. AUTHENTICATED');

      emit(
        AuthAuthenticated(user),
      );


    } catch (e, stackTrace) {


      emit(
        AuthError(
         "Invalid username or password",
        ),
      );
    }

    print('========== LOGIN END ==========');
  }


  Future<void> _logout(
      LogoutRequested event,
      Emitter<AuthState> emit,
      ) async {
    try {
      await repository.logout();

      emit(AuthUnauthenticated());
    } catch (e) {
      emit(
        AuthError(
          'Logout failed',
        ),
      );
    }
  }
}