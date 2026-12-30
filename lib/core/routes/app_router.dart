import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../config/env_config.dart';
import '../network/api_client.dart';
import '../synchronization/vehicle_service_synchronizer.dart';

import '../../dev/design_system/pages/design_system_page.dart';

import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/register_page.dart';
import '../../features/auth/providers/auth_provider.dart';

import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/dashboard/providers/dashboard_provider.dart';
import '../../features/dashboard/repositories/dashboard_repository.dart';

import '../../features/expense/pages/expense_page.dart';
import '../../features/expense/providers/expense_provider.dart';
import '../../features/expense/repositories/expense_repository.dart';

import '../../features/income/pages/income_page.dart';
import '../../features/income/providers/income_provider.dart';
import '../../features/income/repositories/income_repository.dart';

import '../../features/onboarding/pages/onboarding_page.dart';

import '../../features/profile/pages/profile_page.dart';
import '../../features/profile/providers/profile_provider.dart';
import '../../features/profile/repositories/profile_api_repository.dart';

import '../../features/reports/pages/financial_report_page.dart';
import '../../features/reports/providers/financial_report_provider.dart';
import '../../features/reports/repositories/financial_report_repository.dart';

import '../../features/service_reminder/pages/service_reminder_page.dart';
import '../../features/service_reminder/providers/service_reminder_provider.dart';
import '../../features/service_reminder/repositories/service_reminder_repository.dart';

import '../../features/settings/pages/settings_page.dart';
import '../../features/splash/pages/splash_page.dart';

import '../../features/vehicle/pages/vehicle_api_page.dart';
import '../../features/vehicle/providers/vehicle_api_provider.dart';
import '../../features/vehicle/repositories/vehicle_api_repository.dart';

import '../../shared/animations/app_page_transition.dart';
import '../../shared/animations/fade_slide_animation.dart';

import '../../shared/widgets/error_page.dart';
import '../../shared/widgets/main_navigation.dart';

import 'app_routes.dart';

/// Konfigurasi navigasi aplikasi RIDEON.
class AppRouter {
  AppRouter._();

  // Memeriksa akses development tools.
  static bool canEnableDevelopmentTools({
    required bool isDebug,
    required bool isDevelopment,
  }) {
    return isDebug && isDevelopment;
  }

  static bool get enableDevelopmentTools => canEnableDevelopmentTools(
    isDebug: kDebugMode,
    isDevelopment: EnvConfig.isDevelopment,
  );

  // Menentukan daftar route publik.
  static bool _isPublicRoute(String path) {
    return path == AppRoutes.splash ||
        path == AppRoutes.onboarding ||
        path == AppRoutes.login ||
        path == AppRoutes.register;
  }

  // Melindungi route berdasarkan sesi autentikasi.
  static String? _redirect(AuthProvider? auth, GoRouterState state) {
    final path = state.uri.path;

    final isSplash = path == AppRoutes.splash;

    final isPublic = _isPublicRoute(path);

    // Development tools hanya tersedia pada debug.
    if (path == AppRoutes.designSystem && enableDevelopmentTools) {
      return null;
    }

    if (auth == null) {
      return isPublic ? null : AppRoutes.login;
    }

    // Menunggu pemulihan sesi pengguna.
    if (!auth.isInitialized) {
      return isSplash ? null : AppRoutes.splash;
    }

    if (isSplash) {
      return null;
    }

    // Mengarahkan pengguna aktif ke Dashboard.
    if (auth.isAuthenticated && isPublic) {
      return AppRoutes.dashboard;
    }

    // Melindungi halaman khusus pengguna.
    if (!auth.isAuthenticated && !isPublic) {
      return AppRoutes.login;
    }

    return null;
  }

  // Membuat konfigurasi router.
  static GoRouter createRouter({
    String initialLocation = AppRoutes.splash,
    AuthProvider? authProvider,
  }) {
    return GoRouter(
      initialLocation: initialLocation,

      // Memperbarui route ketika sesi berubah.
      refreshListenable: authProvider,

      redirect: (context, state) {
        return _redirect(authProvider, state);
      },

      errorBuilder: (context, state) {
        return const ErrorPage();
      },

      routes: [
        // Splash Screen.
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

        // Scope provider pengguna aktif.
        ShellRoute(
          builder: (context, state, child) {
            final auth = context.watch<AuthProvider>();

            final user = auth.user;

            if (!auth.isAuthenticated || user == null) {
              return const SizedBox.shrink();
            }

            return MultiProvider(
              // Memisahkan data berdasarkan akun pengguna.
              key: ValueKey(user.id),

              providers: [
                // Provider pendapatan dan tip.
                ChangeNotifierProvider<IncomeProvider>(
                  lazy: false,
                  create: (context) {
                    return IncomeProvider(
                      repository: IncomeRepository(
                        apiClient: context.read<ApiClient>(),
                      ),
                    )..loadTransactions();
                  },
                ),

                // Provider pengeluaran.
                ChangeNotifierProvider<ExpenseProvider>(
                  lazy: false,
                  create: (context) {
                    return ExpenseProvider(
                      repository: ExpenseRepository(
                        apiClient: context.read<ApiClient>(),
                      ),
                    )..loadTransactions();
                  },
                ),

                // Provider kendaraan dari backend.
                ChangeNotifierProvider<VehicleApiProvider>(
                  lazy: false,
                  create: (context) {
                    return VehicleApiProvider(
                      repository: VehicleApiRepository(
                        apiClient: context.read<ApiClient>(),
                      ),
                    )..loadVehicles();
                  },
                ),

                // Provider jadwal dan riwayat servis.
                ChangeNotifierProvider<ServiceReminderProvider>(
                  lazy: false,
                  create: (context) {
                    return ServiceReminderProvider(
                      repository: ServiceReminderRepository(
                        apiClient: context.read<ApiClient>(),
                      ),
                    )..loadReminders();
                  },
                ),

                // Provider ringkasan Dashboard.
                ChangeNotifierProvider<DashboardProvider>(
                  lazy: false,
                  create: (context) {
                    return DashboardProvider(
                      repository: DashboardRepository(
                        apiClient: context.read<ApiClient>(),
                      ),
                      incomeProvider: context.read<IncomeProvider>(),
                      expenseProvider: context.read<ExpenseProvider>(),
                      serviceProvider: context.read<ServiceReminderProvider>(),
                    )..loadDashboard();
                  },
                ),

                // Provider laporan keuangan.
                ChangeNotifierProvider<FinancialReportProvider>(
                  lazy: false,
                  create: (context) {
                    return FinancialReportProvider(
                      repository: FinancialReportRepository(
                        apiClient: context.read<ApiClient>(),
                      ),
                      incomeProvider: context.read<IncomeProvider>(),
                      expenseProvider: context.read<ExpenseProvider>(),
                    )..loadReport();
                  },
                ),

                // Provider profil pengguna.
                ChangeNotifierProvider<ProfileProvider>(
                  lazy: false,
                  create: (context) {
                    return ProfileProvider(
                      repository: ProfileApiRepository(
                        apiClient: context.read<ApiClient>(),
                      ),
                      authProvider: context.read<AuthProvider>(),
                    )..loadProfile();
                  },
                ),

                // Sinkronisasi kendaraan dengan service reminder.
                Provider<VehicleServiceSynchronizer>(
                  lazy: false,
                  create: (context) {
                    return VehicleServiceSynchronizer(
                      vehicleProvider: context.read<VehicleApiProvider>(),
                      serviceProvider: context.read<ServiceReminderProvider>(),
                      dashboardProvider: context.read<DashboardProvider>(),
                    );
                  },
                  dispose: (_, synchronizer) {
                    synchronizer.dispose();
                  },
                ),
              ],

              child: child,
            );
          },

          routes: [
            // Navigasi utama aplikasi.
            StatefulShellRoute.indexedStack(
              builder: (context, state, navigationShell) {
                return MainNavigation(navigationShell: navigationShell);
              },

              branches: [
                // Dashboard.
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: AppRoutes.dashboard,
                      name: AppRoutes.dashboardName,
                      builder: (context, state) {
                        return const FadeSlideAnimation(child: DashboardPage());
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
                        return const FadeSlideAnimation(child: IncomePage());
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
                        return const FadeSlideAnimation(child: ExpensePage());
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
                        return const FadeSlideAnimation(child: ProfilePage());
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
                  child: const VehicleApiPage(),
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
                  child: ServiceReminderPage(
                    vehicleId: state.uri.queryParameters['vehicleId'],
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
          ],
        ),

        // Route khusus development.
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
