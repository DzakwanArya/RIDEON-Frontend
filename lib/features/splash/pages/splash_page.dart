import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../onboarding/services/onboarding_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  bool _started = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.75,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();
    _initializeApp();
  }

  // Pulihkan sesi sebelum menentukan halaman tujuan.
  Future<void> _initializeApp() async {
    if (_started) return;
    _started = true;

    try {
      final auth = context.read<AuthProvider>();

      await Future.wait<void>([
        auth.initialize(),
        Future<void>.delayed(const Duration(milliseconds: 1800)),
      ]);

      if (!mounted) return;

      if (auth.isAuthenticated) {
        context.goNamed(AppRoutes.dashboardName);
        return;
      }

      bool onboardingCompleted = false;

      try {
        onboardingCompleted = await OnboardingService.isCompleted();
      } catch (_) {
        onboardingCompleted = false;
      }

      if (!mounted) return;

      context.goNamed(
        onboardingCompleted
            ? AppRoutes.loginName
            : AppRoutes.onboardingName,
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Belum bisa memeriksa sesi. Periksa koneksi lalu coba lagi.';
        _started = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF0FDF4),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Spacer(),
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: Column(
                              children: [
                                Container(
                                  width: 108,
                                  height: 108,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(32),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.25,
                                        ),
                                        blurRadius: 35,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.two_wheeler_rounded,
                                    size: 62,
                                    color: Color(0xFF14532D),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                Text(
                                  'RIDEON',
                                  style: theme.textTheme.displaySmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 3,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF14532D),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Ride Smart, Earn More.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: isDark
                                        ? AppColors.primaryLight
                                        : AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (_errorMessage == null)
                          const SizedBox(
                            width: 96,
                            child: ClipRRect(
                              borderRadius: BorderRadius.all(
                                Radius.circular(20),
                              ),
                              child: LinearProgressIndicator(
                                minHeight: 4,
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        else ...[
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _initializeApp,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                        const SizedBox(height: 24),
                        Text(
                          'Teman perjalanan produktifmu.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}