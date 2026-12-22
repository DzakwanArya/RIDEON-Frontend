import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_router.dart';
import 'core/theme/theme_provider.dart';

class RideonApp extends StatefulWidget {
  const RideonApp({super.key});

  @override
  State<RideonApp> createState() => _RideonAppState();
}

class _RideonAppState extends State<RideonApp> {
  // Menyimpan router agar tidak dibuat ulang saat tema berubah
  late final GoRouter _router = AppRouter.createRouter();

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

      // Konfigurasi routing aplikasi
      routerConfig: _router,

      // Konfigurasi light mode
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF22C55E),
          brightness: Brightness.light,
        ),
      ),

      // Konfigurasi dark mode
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF22C55E),
          brightness: Brightness.dark,
        ),
      ),

      // Mengikuti preferensi tema pengguna
      themeMode: themeProvider.themeMode,
    );
  }
}
