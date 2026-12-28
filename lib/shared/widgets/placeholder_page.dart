import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';

class PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderPage({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Menyesuaikan warna ikon dengan tema aktif
    final iconColor = isDark ? AppColors.primaryLight : AppColors.primaryDark;

    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),

      // Tampilan sementara halaman fitur
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 80, color: iconColor),
              const SizedBox(height: 24),
              Text(title, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text(
                'Halaman sedang dalam pengembangan',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Kembali ke halaman dashboard
              FilledButton.icon(
                onPressed: () {
                  context.goNamed(AppRoutes.dashboardName);
                },
                icon: const Icon(Icons.home_outlined),
                label: const Text('Kembali ke Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
