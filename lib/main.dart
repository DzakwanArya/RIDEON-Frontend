import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/env_config.dart';
import 'core/network/api_client.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/theme/theme_provider.dart';

Future<void> main() async {
  // Inisialisasi Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Memvalidasi konfigurasi environment
  EnvConfig.validate();

  // Memuat preferensi tema pengguna
  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  // Mendaftarkan dependency global aplikasi
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => themeProvider),

        // Penyimpanan token autentikasi
        Provider<SecureStorageService>(create: (_) => SecureStorageService()),

        // HTTP client global
        Provider<ApiClient>(
          create: (context) => ApiClient(context.read<SecureStorageService>()),
          dispose: (_, client) => client.dispose(),
        ),
      ],
      child: const RideonApp(),
    ),
  );
}
