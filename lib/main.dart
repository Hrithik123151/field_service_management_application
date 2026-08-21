import 'package:dio/dio.dart';
import 'package:field_service_management_application/presentation/bloc/jobs/jobs_bloc.dart';
import 'package:field_service_management_application/presentation/widget/connectivity_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/notification_service.dart';
import 'core/storage/secure_storage_service.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/job_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/job_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/job_repository.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/bloc/auth/auth_state.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ==========================================================
  // NOTIFICATION
  // ==========================================================

  await NotificationService.instance.initialize();

  // ==========================================================
  // LOAD SAVED THEME
  // ==========================================================

  final prefs = await SharedPreferences.getInstance();

  final savedTheme = prefs.getString('theme_mode');

  final ThemeMode initialThemeMode =
  savedTheme == 'dark'
      ? ThemeMode.dark
      : ThemeMode.light;

  // ==========================================================
  // DIO
  // ==========================================================

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // ==========================================================
  // STORAGE
  // ==========================================================

  final secureStorage = SecureStorageService();

  // ==========================================================
  // AUTH
  // ==========================================================

  final authRemoteDataSource = AuthRemoteDataSource(dio);

  final AuthRepository authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    secureStorage: secureStorage,
  );

  // ==========================================================
  // JOB
  // ==========================================================

  final jobRemoteDataSource = JobRemoteDataSource(dio);

  final JobRepository jobRepository = JobRepositoryImpl(
    remoteDataSource: jobRemoteDataSource,
  );

  // ==========================================================
  // RUN APP
  // ==========================================================

  runApp(
    MyApp(
      repository: authRepository,
      secureStorage: secureStorage,
      jobRepository: jobRepository,
      initialThemeMode: initialThemeMode,
    ),
  );
}

// ============================================================
// MY APP
// ============================================================

class MyApp extends StatefulWidget {
  final AuthRepository repository;
  final SecureStorageService secureStorage;
  final JobRepository jobRepository;
  final ThemeMode initialThemeMode;

  const MyApp({
    super.key,
    required this.repository,
    required this.secureStorage,
    required this.jobRepository,
    required this.initialThemeMode,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

// ============================================================
// MY APP STATE
// ============================================================

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();

    _themeMode = widget.initialThemeMode;
  }

  // ==========================================================
  // TOGGLE THEME
  // ==========================================================

  Future<void> toggleTheme() async {
    final newTheme =
    _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;

    setState(() {
      _themeMode = newTheme;
    });

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'theme_mode',
      newTheme == ThemeMode.dark
          ? 'dark'
          : 'light',
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // ======================================================
        // AUTH BLOC
        // ======================================================

        BlocProvider(
          create: (_) => AuthBloc(
            repository: widget.repository,
            secureStorage: widget.secureStorage,
          )..add(
            CheckAuthStatus(),
          ),
        ),

        // ======================================================
        // JOB BLOC
        // ======================================================

        BlocProvider(
          create: (_) => JobBloc(
            repository: widget.jobRepository,
          ),
        ),
      ],

      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        title: 'FieldForce',

        // ======================================================
        // GLOBAL THEME
        // ======================================================

        themeMode: _themeMode,

        // ======================================================
        // LIGHT
        // ======================================================

        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          colorSchemeSeed: const Color(0xFF1565C0),
        ),

        // ======================================================
        // DARK
        // ======================================================

        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xFF1565C0),
        ),

        // ======================================================
        // APP FLOW
        // ======================================================

        home: ConnectivityBanner(
          child: AuthWrapper(
            isDarkMode: _themeMode == ThemeMode.dark,
            onToggleTheme: toggleTheme,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// AUTH WRAPPER
// ============================================================

class AuthWrapper extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const AuthWrapper({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {



      /*  if (state is AuthInitial) {
          return const SplashScreen();
        }*/




        if (state is AuthAuthenticated) {
          return HomeScreen(
            isDarkMode: isDarkMode,
            onToggleTheme: onToggleTheme,
          );
        }



        if (state is AuthUnauthenticated || state is AuthLoading ||state is AuthError) {
          return const LoginScreen();
        }



        return const SplashScreen();
      },
    );
  }
}