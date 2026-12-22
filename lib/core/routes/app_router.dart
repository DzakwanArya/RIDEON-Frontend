import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/pages/dashboard_page.dart';
import '../../shared/widgets/error_page.dart';
import '../../shared/widgets/placeholder_page.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  // Membuat konfigurasi router aplikasi
  static GoRouter createRouter({String initialLocation = AppRoutes.dashboard}) {
    return GoRouter(
      initialLocation: initialLocation,

      // Menangani route yang tidak ditemukan
      errorBuilder: (context, state) => const ErrorPage(),

      routes: [
        // Public routes
        GoRoute(
          path: AppRoutes.splash,
          name: AppRoutes.splashName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Splash Screen',
            icon: Icons.two_wheeler_rounded,
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          name: AppRoutes.onboardingName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Onboarding',
            icon: Icons.explore_outlined,
          ),
        ),
        GoRoute(
          path: AppRoutes.login,
          name: AppRoutes.loginName,
          builder: (context, state) =>
              const PlaceholderPage(title: 'Login', icon: Icons.login_rounded),
        ),
        GoRoute(
          path: AppRoutes.register,
          name: AppRoutes.registerName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Register',
            icon: Icons.person_add_outlined,
          ),
        ),

        // Main routes
        GoRoute(
          path: AppRoutes.dashboard,
          name: AppRoutes.dashboardName,
          builder: (context, state) => const DashboardPage(),
        ),
        GoRoute(
          path: AppRoutes.income,
          name: AppRoutes.incomeName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Income',
            icon: Icons.trending_up_rounded,
          ),
        ),
        GoRoute(
          path: AppRoutes.expense,
          name: AppRoutes.expenseName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Expense',
            icon: Icons.trending_down_rounded,
          ),
        ),
        GoRoute(
          path: AppRoutes.vehicle,
          name: AppRoutes.vehicleName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Vehicle',
            icon: Icons.two_wheeler_rounded,
          ),
        ),
        GoRoute(
          path: AppRoutes.serviceReminder,
          name: AppRoutes.serviceReminderName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Service Reminder',
            icon: Icons.build_outlined,
          ),
        ),
        GoRoute(
          path: AppRoutes.reports,
          name: AppRoutes.reportsName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Financial Reports',
            icon: Icons.bar_chart_rounded,
          ),
        ),
        GoRoute(
          path: AppRoutes.profile,
          name: AppRoutes.profileName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Profile',
            icon: Icons.person_outline_rounded,
          ),
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: AppRoutes.settingsName,
          builder: (context, state) => const PlaceholderPage(
            title: 'Settings',
            icon: Icons.settings_outlined,
          ),
        ),
      ],
    );
  }
}
