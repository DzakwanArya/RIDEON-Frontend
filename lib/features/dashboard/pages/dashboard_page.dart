import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/theme_provider.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('RIDEON'),
        centerTitle: true,
        actions: [
          // Pengaturan tema aplikasi
          PopupMenuButton<ThemeMode>(
            icon: const Icon(Icons.brightness_6_outlined),
            initialValue: themeProvider.themeMode,
            onSelected: (mode) async {
              await themeProvider.setThemeMode(mode);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: ThemeMode.light, child: Text('Light Mode')),
              PopupMenuItem(value: ThemeMode.dark, child: Text('Dark Mode')),
              PopupMenuItem(
                value: ThemeMode.system,
                child: Text('System Mode'),
              ),
            ],
          ),
        ],
      ),

      // Halaman pengujian navigasi
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(
            Icons.two_wheeler_rounded,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'RIDEON',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          const Text('Ride Smart, Earn More', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          const Center(
            child: Chip(
              avatar: Icon(Icons.check_circle_outline),
              label: Text('Routing & Navigation Ready'),
            ),
          ),
          const SizedBox(height: 24),

          // Daftar navigasi fitur utama
          Text('Main Routes', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),

          _buildRouteTile(
            context,
            title: 'Income',
            icon: Icons.trending_up_rounded,
            routeName: AppRoutes.incomeName,
          ),
          _buildRouteTile(
            context,
            title: 'Expense',
            icon: Icons.trending_down_rounded,
            routeName: AppRoutes.expenseName,
          ),
          _buildRouteTile(
            context,
            title: 'Vehicle',
            icon: Icons.two_wheeler_rounded,
            routeName: AppRoutes.vehicleName,
          ),
          _buildRouteTile(
            context,
            title: 'Service Reminder',
            icon: Icons.build_outlined,
            routeName: AppRoutes.serviceReminderName,
          ),
          _buildRouteTile(
            context,
            title: 'Financial Reports',
            icon: Icons.bar_chart_rounded,
            routeName: AppRoutes.reportsName,
          ),
          _buildRouteTile(
            context,
            title: 'Profile',
            icon: Icons.person_outline_rounded,
            routeName: AppRoutes.profileName,
          ),
          _buildRouteTile(
            context,
            title: 'Settings',
            icon: Icons.settings_outlined,
            routeName: AppRoutes.settingsName,
          ),

          const SizedBox(height: 24),

          // Daftar navigasi halaman publik
          Text('Public Routes', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),

          _buildRouteTile(
            context,
            title: 'Splash Screen',
            icon: Icons.two_wheeler_rounded,
            routeName: AppRoutes.splashName,
          ),
          _buildRouteTile(
            context,
            title: 'Onboarding',
            icon: Icons.explore_outlined,
            routeName: AppRoutes.onboardingName,
          ),
          _buildRouteTile(
            context,
            title: 'Login',
            icon: Icons.login_rounded,
            routeName: AppRoutes.loginName,
          ),
          _buildRouteTile(
            context,
            title: 'Register',
            icon: Icons.person_add_outlined,
            routeName: AppRoutes.registerName,
          ),

          const SizedBox(height: 24),

          // Menguji penanganan route tidak valid
          OutlinedButton.icon(
            onPressed: () {
              context.push('/invalid-route');
            },
            icon: const Icon(Icons.error_outline),
            label: const Text('Test Error Page'),
          ),
        ],
      ),
    );
  }

  // Komponen reusable untuk navigasi halaman
  Widget _buildRouteTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String routeName,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () {
          context.pushNamed(routeName);
        },
      ),
    );
  }
}
