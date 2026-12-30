import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

import 'features/auth/providers/auth_provider.dart';

/// Widget utama aplikasi RIDEON.
class RideonApp extends StatefulWidget {
  const RideonApp({super.key});

  @override
  State<RideonApp> createState() => _RideonAppState();
}

class _RideonAppState extends State<RideonApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    // Menghubungkan router dengan status autentikasi.
    _router = AppRouter.createRouter(
      authProvider: context.read<AuthProvider>(),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp.router(
      title: 'RIDEON',
      debugShowCheckedModeBanner: false,

      // Konfigurasi navigasi aplikasi.
      routerConfig: _router,

      // Design System RIDEON.
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // Mengikuti preferensi tema pengguna.
      themeMode: themeProvider.themeMode,
    );
  }
}