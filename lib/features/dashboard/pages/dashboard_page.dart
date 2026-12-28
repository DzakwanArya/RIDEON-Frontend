import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/app_card.dart';

/// Dashboard sementara untuk pengujian navigasi.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  // Membuat menu navigasi
  Widget _buildRouteTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String routeName,
    String? subtitle,
  }) {
    final theme = Theme.of(context);

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.pushNamed(routeName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('RIDEON'),
        centerTitle: true,
        actions: [
          // Mengubah tema aplikasi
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

      body: ListView(
        padding: AppSpacing.pageInsets,
        children: [
          // Identitas aplikasi
          Icon(
            Icons.two_wheeler_rounded,
            size: 72,
            color: theme.colorScheme.primary,
          ),

          AppSpacing.verticalLG,

          Text(
            'RIDEON',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge,
          ),

          AppSpacing.verticalSM,

          Text(
            'Ride Smart, Earn More',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),

          AppSpacing.verticalLG,

          const Center(child: Chip(label: Text('Routing & Navigation Ready'))),

          AppSpacing.verticalXL,

          // Menu utama aplikasi
          Text('Main Routes', style: theme.textTheme.titleLarge),

          AppSpacing.verticalMD,

          _buildRouteTile(
            context,
            title: 'Income Tracker',
            icon: Icons.trending_up_rounded,
            routeName: AppRoutes.incomeName,
          ),
          _buildRouteTile(
            context,
            title: 'Expense Tracker',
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

          AppSpacing.verticalXL,

          // Menu public routes
          Text('Public Routes', style: theme.textTheme.titleLarge),

          AppSpacing.verticalMD,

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

          // Menu khusus development
          if (AppRouter.enableDevelopmentTools) ...[
            AppSpacing.verticalXL,

            Text('Development Tools', style: theme.textTheme.titleLarge),

            AppSpacing.verticalXS,

            Text(
              'Khusus pengembangan aplikasi RIDEON.',
              style: theme.textTheme.bodySmall,
            ),

            AppSpacing.verticalMD,

            _buildRouteTile(
              context,
              title: 'Design System Preview',
              subtitle: 'Design tokens & UI components',
              icon: Icons.palette_outlined,
              routeName: AppRoutes.designSystemName,
            ),
          ],

          AppSpacing.verticalXL,

          // Pengujian halaman error
          OutlinedButton.icon(
            onPressed: () {
              context.push('/invalid-route');
            },
            icon: const Icon(Icons.error_outline),
            label: const Text('Test Error Page'),
          ),

          AppSpacing.verticalXL,
        ],
      ),
    );
  }
}
