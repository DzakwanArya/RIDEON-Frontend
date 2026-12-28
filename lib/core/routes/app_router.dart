import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/env_config.dart';

import '../../dev/design_system/pages/design_system_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/register_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/expense/pages/expense_page.dart';
import '../../features/expense/providers/expense_provider.dart';
import '../../features/income/pages/income_page.dart';
import '../../features/income/providers/income_provider.dart';
import '../../features/onboarding/pages/onboarding_page.dart';
import '../../features/profile/pages/profile_page.dart';
import '../../features/profile/providers/profile_provider.dart';
import '../../features/reports/pages/financial_report_page.dart';
import '../../features/service_reminder/pages/service_reminder_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/splash/pages/splash_page.dart';
import '../../features/vehicle/pages/vehicle_page.dart';
import '../../features/vehicle/providers/vehicle_provider.dart';

import '../../shared/animations/app_page_transition.dart';
import '../../shared/animations/fade_slide_animation.dart';
import '../../shared/widgets/error_page.dart';
import '../../shared/widgets/main_navigation.dart';

import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  // Provider kendaraan bersama.
  static final VehicleProvider _vehicleProvider =
      VehicleProvider()..loadVehicles();

  static bool canEnableDevelopmentTools({
    required bool isDebug,
    required bool isDevelopment,
  }) {
    return isDebug && isDevelopment;
  }

  static bool get enableDevelopmentTools =>
      canEnableDevelopmentTools(
        isDebug: kDebugMode,
        isDevelopment: EnvConfig.isDevelopment,
      );

  static GoRouter createRouter({
    String initialLocation = AppRoutes.splash,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      errorBuilder: (context, state) =>
          const ErrorPage(),
      routes: [
        // Splash screen.
        GoRoute(
          path: AppRoutes.splash,
          name: AppRoutes.splashName,
          pageBuilder: (context, state) {
            return AppPageTransition.fade(
              state: state,
              child: const SplashPage(),
            );
          },
        ),

        // Onboarding.
        GoRoute(
          path: AppRoutes.onboarding,
          name: AppRoutes.onboardingName,
          pageBuilder: (context, state) {
            return AppPageTransition.fade(
              state: state,
              child: const OnboardingPage(),
            );
          },
        ),

        // Login.
        GoRoute(
          path: AppRoutes.login,
          name: AppRoutes.loginName,
          pageBuilder: (context, state) {
            return AppPageTransition.slide(
              state: state,
              child: const LoginPage(),
            );
          },
        ),

        // Register.
        GoRoute(
          path: AppRoutes.register,
          name: AppRoutes.registerName,
          pageBuilder: (context, state) {
            return AppPageTransition.slide(
              state: state,
              child: const RegisterPage(),
            );
          },
        ),

        // Navigasi utama aplikasi.
        StatefulShellRoute.indexedStack(
          builder: (
            context,
            state,
            navigationShell,
          ) {
            return MultiProvider(
              providers: [
                ChangeNotifierProvider<IncomeProvider>(
                  lazy: false,
                  create: (_) =>
                      IncomeProvider()..loadTransactions(),
                ),
                ChangeNotifierProvider<ExpenseProvider>(
                  lazy: false,
                  create: (_) =>
                      ExpenseProvider()..loadTransactions(),
                ),
                ChangeNotifierProvider<VehicleProvider>.value(
                  value: _vehicleProvider,
                ),
                ChangeNotifierProvider<ProfileProvider>(
                  lazy: false,
                  create: (_) =>
                      ProfileProvider()..loadProfile(),
                ),
              ],
              child: MainNavigation(
                navigationShell: navigationShell,
              ),
            );
          },
          branches: [
            // Dashboard.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.dashboard,
                  name: AppRoutes.dashboardName,
                  builder: (context, state) {
                    return const FadeSlideAnimation(
                      child: DashboardPage(),
                    );
                  },
                ),
              ],
            ),

            // Income Tracker.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.income,
                  name: AppRoutes.incomeName,
                  builder: (context, state) {
                    return const FadeSlideAnimation(
                      child: IncomePage(),
                    );
                  },
                ),
              ],
            ),

            // Expense Tracker.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.expense,
                  name: AppRoutes.expenseName,
                  builder: (context, state) {
                    return const FadeSlideAnimation(
                      child: ExpensePage(),
                    );
                  },
                ),
              ],
            ),

            // Financial Report.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.reports,
                  name: AppRoutes.reportsName,
                  builder: (context, state) {
                    return const FadeSlideAnimation(
                      child: FinancialReportPage(),
                    );
                  },
                ),
              ],
            ),

            // Profile.
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profile,
                  name: AppRoutes.profileName,
                  builder: (context, state) {
                    return const FadeSlideAnimation(
                      child: ProfilePage(),
                    );
                  },
                ),
              ],
            ),
          ],
        ),

        // Vehicle Management.
        GoRoute(
          path: AppRoutes.vehicle,
          name: AppRoutes.vehicleName,
          pageBuilder: (context, state) {
            return AppPageTransition.slide(
              state: state,
              child:
                  ChangeNotifierProvider<VehicleProvider>.value(
                value: _vehicleProvider,
                child: const VehiclePage(),
              ),
            );
          },
        ),

        // Service Reminder.
        GoRoute(
          path: AppRoutes.serviceReminder,
          name: AppRoutes.serviceReminderName,
          pageBuilder: (context, state) {
            return AppPageTransition.slide(
              state: state,
              child:
                  ChangeNotifierProvider<VehicleProvider>.value(
                value: _vehicleProvider,
                child: ServiceReminderPage(
                  vehicleId:
                      state.uri.queryParameters['vehicleId'],
                ),
              ),
            );
          },
        ),

        // Settings.
        GoRoute(
          path: AppRoutes.settings,
          name: AppRoutes.settingsName,
          pageBuilder: (context, state) {
            return AppPageTransition.slide(
              state: state,
              child: const SettingsPage(),
            );
          },
        ),

        // Development tools.
        if (enableDevelopmentTools)
          GoRoute(
            path: AppRoutes.designSystem,
            name: AppRoutes.designSystemName,
            pageBuilder: (context, state) {
              return AppPageTransition.fade(
                state: state,
                child: const DesignSystemPage(),
              );
            },
          ),
      ],
    );
  }
}