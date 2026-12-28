import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_button.dart';
import '../models/onboarding_item.dart';
import '../services/onboarding_service.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();

  int _currentPage = 0;
  bool _isLoading = false;

  // Konten fitur utama aplikasi.
  static const List<OnboardingItem> _items = [
    OnboardingItem(
      title: 'Penghasilan lebih terarah.',
      description:
          'Catat pendapatan harian dan tip dari customer '
          'dengan mudah dalam satu aplikasi.',
      badge: 'INCOME TRACKER',
      previewTitle: 'Pendapatan hari ini',
      previewValue: 'Rp165.000',
      previewSubtitle: '+ Rp15.000 tip customer',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF22C55E),
    ),
    OnboardingItem(
      title: 'Pengeluaran lebih terkendali.',
      description:
          'Pantau biaya bensin, makan, parkir, dan kebutuhan '
          'operasional untuk mengetahui keuntungan bersihmu.',
      badge: 'FINANCIAL TRACKER',
      previewTitle: 'Pendapatan bersih',
      previewValue: 'Rp130.000',
      previewSubtitle: 'Pengeluaran Rp35.000',
      icon: Icons.bar_chart_rounded,
      color: Color(0xFFA78BFA),
    ),
    OnboardingItem(
      title: 'Motor sehat, rezeki lancar.',
      description:
          'Atur pengingat service berdasarkan tanggal terakhir '
          'dan interval service motor kesayanganmu.',
      badge: 'SERVICE REMINDER',
      previewTitle: 'Service berikutnya',
      previewValue: '7 Hari',
      previewSubtitle: 'Honda Beat',
      icon: Icons.build_rounded,
      color: Color(0xFFF59E0B),
    ),
  ];

  bool get _isLastPage => _currentPage == _items.length - 1;

  // Menyimpan status dan membuka halaman login.
  Future<void> _completeOnboarding() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      await OnboardingService.complete();

      if (!mounted) return;

      context.go('/login');
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menyimpan pengaturan. Silakan coba lagi.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Navigasi menuju halaman berikutnya.
  Future<void> _nextPage() async {
    if (_isLoading) return;

    if (_isLastPage) {
      await _completeOnboarding();
      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Header onboarding.
  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.two_wheeler_rounded,
            color: Color(0xFF14532D),
            size: 26,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'RIDEON',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: isDark
                ? AppColors.primaryLight
                : AppColors.primaryDark,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: _isLoading ? null : _completeOnboarding,
          child: const Text('Lewati'),
        ),
      ],
    );
  }

  // Ilustrasi BentoCard untuk setiap fitur.
  Widget _buildFeaturePreview(
    BuildContext context,
    OnboardingItem item,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            item.color.withValues(
              alpha: isDark ? 0.25 : 0.20,
            ),
            item.color.withValues(
              alpha: isDark ? 0.08 : 0.05,
            ),
          ],
        ),
        border: Border.all(
          color: item.color.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: item.color,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  item.icon,
                  size: 34,
                  color: const Color(0xFF111827),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.auto_awesome_rounded,
                color: item.color,
                size: 26,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            item.previewTitle,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            item.previewValue,
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),

          // Informasi tambahan fitur.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: isDark
                      ? AppColors.primaryLight
                      : AppColors.primaryDark,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.previewSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Konten setiap halaman onboarding.
  Widget _buildPage(
    BuildContext context,
    OnboardingItem item,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 32)
                  .clamp(0.0, double.infinity)
                  .toDouble(),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 480,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFeaturePreview(context, item),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item.badge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: isDark
                              ? AppColors.primaryLight
                              : AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      item.title,
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      item.description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.6,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Indikator posisi halaman.
  Widget _buildIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _items.length,
        (index) {
          final isActive = index == _currentPage;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }

  // Tombol navigasi bagian bawah.
  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIndicator(),
          const SizedBox(height: 24),
          AppButton(
            label: _isLastPage
                ? 'Mulai Sekarang'
                : 'Selanjutnya',
            icon: _isLastPage
                ? Icons.rocket_launch_rounded
                : Icons.arrow_forward_rounded,
            isLoading: _isLoading,
            onPressed: _nextPage,
          ),
          const SizedBox(height: 12),
          if (_currentPage > 0)
            TextButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      _pageController.previousPage(
                        duration:
                            const Duration(milliseconds: 350),
                        curve: Curves.easeInOut,
                      );
                    },
              child: const Text('Kembali'),
            )
          else
            const SizedBox(height: 48),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 600,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    8,
                  ),
                  child: _buildHeader(context),
                ),

                // Halaman onboarding dapat digeser.
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _items.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return _buildPage(
                        context,
                        _items[index],
                      );
                    },
                  ),
                ),

                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}