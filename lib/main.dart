import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';

import 'core/config/env_config.dart';
import 'core/network/api_client.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/theme/theme_provider.dart';

import 'features/auth/providers/auth_provider.dart';
import 'features/auth/repositories/auth_repository.dart';

Future<void> main() async {
  // Inisialisasi Flutter.
  WidgetsFlutterBinding.ensureInitialized();

  // Memvalidasi konfigurasi environment.
  EnvConfig.validate();

  // Memuat preferensi tema pengguna.
  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  runApp(
    MultiProvider(
      providers: [
        // Provider tema aplikasi.
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => themeProvider,
        ),

        // Penyimpanan token autentikasi.
        Provider<SecureStorageService>(
          create: (_) => SecureStorageService(),
        ),

        // HTTP client aplikasi.
        Provider<ApiClient>(
          create: (context) {
            return ApiClient(
              context.read<SecureStorageService>(),
            );
          },
          dispose: (_, client) => client.dispose(),
        ),

        // Repository autentikasi backend.
        Provider<AuthRepository>(
          create: (context) {
            return AuthRepository(
              apiClient: context.read<ApiClient>(),
              storage: context.read<SecureStorageService>(),
            );
          },
        ),

        // Pengelola sesi dan HTTP 401.
        ChangeNotifierProvider<AuthProvider>(
          lazy: false,
          create: (context) {
            final apiClient = context.read<ApiClient>();

            final authProvider = AuthProvider(
              repository: context.read<AuthRepository>(),
              storage: context.read<SecureStorageService>(),
            );

            // Menghubungkan interceptor dengan sesi global.
            apiClient.setUnauthorizedHandler(
              authProvider.handleUnauthorized,
            );

            return authProvider;
          },
        ),
      ],
      child: const RideonApp(),
    ),
  );
}