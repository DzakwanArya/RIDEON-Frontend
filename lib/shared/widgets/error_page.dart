import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';

class ErrorPage extends StatelessWidget {
  const ErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('RIDEON'), centerTitle: true),

      // Tampilan ketika route tidak ditemukan
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 90,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text('404', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 8),
              const Text('Halaman tidak ditemukan'),
              const SizedBox(height: 24),

              // Mengarahkan pengguna ke dashboard
              FilledButton(
                onPressed: () {
                  context.goNamed(AppRoutes.dashboardName);
                },
                child: const Text('Kembali ke Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
