import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/bento_card.dart';

// Status simulasi pemulihan koneksi
enum _RetryPreviewStatus { error, retrying, success }

/// Widget simulasi error dan pemulihan data.
class InteractiveRetryPreview extends StatefulWidget {
  const InteractiveRetryPreview({super.key});

  @override
  State<InteractiveRetryPreview> createState() =>
      _InteractiveRetryPreviewState();
}

class _InteractiveRetryPreviewState extends State<InteractiveRetryPreview>
    with AutomaticKeepAliveClientMixin {
  // State awal simulasi adalah error
  _RetryPreviewStatus _status = _RetryPreviewStatus.error;

  // Counter jumlah percobaan retry
  int _retryCount = 0;

  Timer? _retryTimer;

  // Mempertahankan state ketika halaman di-scroll
  @override
  bool get wantKeepAlive => true;

  bool get _isRetrying => _status == _RetryPreviewStatus.retrying;

  // Membersihkan timer ketika widget dihapus
  @override
  void dispose() {
    _retryTimer?.cancel();

    super.dispose();
  }

  // Menampilkan feedback kepada pengguna
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Menjalankan simulasi pemulihan koneksi
  void _retryConnection() {
    // Mencegah duplicate retry
    if (_status != _RetryPreviewStatus.error) return;

    _retryTimer?.cancel();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    setState(() {
      _status = _RetryPreviewStatus.retrying;
      _retryCount++;
    });

    // Menyimulasikan koneksi selama 3 detik
    _retryTimer = Timer(const Duration(seconds: 3), () {
      _retryTimer = null;

      if (!mounted) return;

      setState(() {
        _status = _RetryPreviewStatus.success;
      });

      // Menampilkan pesan jika halaman masih aktif
      if (ModalRoute.of(context)?.isCurrent ?? true) {
        _showMessage('Koneksi berhasil! Data berhasil dimuat kembali.');
      }
    });
  }

  // Mengembalikan kondisi menjadi error
  void _simulateError() {
    if (_isRetrying) return;

    _retryTimer?.cancel();
    _retryTimer = null;

    setState(() {
      _status = _RetryPreviewStatus.error;
    });

    _showMessage('Simulasi gangguan koneksi diaktifkan.');
  }

  // Mereset seluruh status dan counter retry
  void _resetSimulation() {
    if (_isRetrying) return;

    _retryTimer?.cancel();
    _retryTimer = null;

    setState(() {
      _status = _RetryPreviewStatus.error;
      _retryCount = 0;
    });

    _showMessage('Simulasi retry berhasil direset.');
  }

  // Menampilkan kondisi koneksi bermasalah
  Widget _buildErrorState() {
    return AppErrorState(
      variant: AppErrorStateVariant.network,
      title: 'Koneksi bermasalah',
      description: 'Periksa koneksi internet dan coba lagi.',
      retryLabel: 'Coba Lagi',
      retryIcon: Icons.refresh_rounded,
      onRetry: _retryConnection,
    );
  }

  // Menampilkan kondisi ketika retry berlangsung
  Widget _buildRetryLoading() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppLoading(
          message: 'Menghubungkan kembali...',
          subtitle: 'Mohon tunggu sebentar',
          size: 44,
        ),

        AppSpacing.verticalLG,

        // Tombol tidak dapat ditekan selama retry
        AppButton(
          label: 'Coba Lagi',
          isLoading: true,
          loadingLabel: 'Memproses...',
          onPressed: null,
        ),
      ],
    );
  }

  // Menampilkan kondisi setelah data berhasil dimuat
  Widget _buildSuccessState(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final successColor = isDark
        ? AppColors.primaryLight
        : AppColors.primaryDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkIncomeCard
                  : AppColors.successContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline_rounded,
              size: 44,
              color: successColor,
            ),
          ),
        ),

        AppSpacing.verticalLG,

        Text(
          'Koneksi berhasil',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),

        AppSpacing.verticalSM,

        Text(
          'Data berhasil dimuat kembali.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        AppSpacing.verticalXL,

        // Data dummy setelah pemulihan koneksi
        const BentoCard(
          title: 'Pendapatan Bersih',
          value: 'Rp130.000',
          subtitle: 'Data berhasil dipulihkan',
          icon: Icons.account_balance_wallet_outlined,
          variant: BentoCardVariant.balance,
          valueFontSize: 28,
          showArrow: false,
        ),

        AppSpacing.verticalLG,

        AppButton(
          label: 'Simulasi Error Kembali',
          icon: Icons.wifi_off_rounded,
          variant: AppButtonVariant.outlined,
          onPressed: _simulateError,
        ),
      ],
    );
  }

  // Memilih tampilan sesuai status retry
  Widget _buildCurrentState(BuildContext context) {
    switch (_status) {
      case _RetryPreviewStatus.error:
        return KeyedSubtree(
          key: const ValueKey('retry-error'),
          child: _buildErrorState(),
        );

      case _RetryPreviewStatus.retrying:
        return KeyedSubtree(
          key: const ValueKey('retry-loading'),
          child: _buildRetryLoading(),
        );

      case _RetryPreviewStatus.success:
        return KeyedSubtree(
          key: const ValueKey('retry-success'),
          child: _buildSuccessState(context),
        );
    }
  }

  // Menampilkan status dan jumlah percobaan
  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color statusColor;
    final Color backgroundColor;
    final IconData statusIcon;
    final String statusMessage;

    switch (_status) {
      case _RetryPreviewStatus.error:
        statusColor = theme.colorScheme.onErrorContainer;
        backgroundColor = theme.colorScheme.errorContainer;
        statusIcon = Icons.error_outline_rounded;
        statusMessage = 'Status: Error';
        break;

      case _RetryPreviewStatus.retrying:
        statusColor = theme.colorScheme.onSurfaceVariant;
        backgroundColor = theme.colorScheme.surfaceContainerHighest;
        statusIcon = Icons.sync_rounded;
        statusMessage = 'Status: Retrying';
        break;

      case _RetryPreviewStatus.success:
        statusColor = isDark ? AppColors.primaryLight : AppColors.primaryDark;

        backgroundColor = isDark
            ? AppColors.darkIncomeCard
            : AppColors.successContainer;

        statusIcon = Icons.check_circle_outline_rounded;
        statusMessage = 'Status: Success';
        break;
    }

    return Container(
      width: double.infinity,
      padding: AppSpacing.cardInsets,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.radiusMD,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 20),

              AppSpacing.horizontalSM,

              Expanded(
                child: Text(
                  statusMessage,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          AppSpacing.verticalSM,

          Text(
            'Jumlah percobaan: $_retryCount kali',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Interactive Retry Simulation',
            style: theme.textTheme.titleMedium,
          ),

          AppSpacing.verticalXS,

          Text(
            'Simulasi gangguan koneksi, retry loading, '
            'dan pemulihan data selama 3 detik.',
            style: theme.textTheme.bodySmall,
          ),

          AppSpacing.verticalLG,

          // Menampilkan transisi antar-status
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  // Mencegah interaksi pada tampilan lama
                  for (final child in previousChildren)
                    ExcludeSemantics(
                      child: ExcludeFocus(child: IgnorePointer(child: child)),
                    ),

                  ?currentChild,
                ],
              );
            },
            child: _buildCurrentState(context),
          ),

          AppSpacing.verticalLG,

          _buildStatus(context),

          AppSpacing.verticalMD,

          // Reset tidak tersedia ketika retry berlangsung
          AppButton(
            label: 'Reset Simulasi Retry',
            icon: Icons.restart_alt_rounded,
            variant: AppButtonVariant.text,
            isDisabled: _isRetrying,
            onPressed: _isRetrying ? null : _resetSimulation,
          ),
        ],
      ),
    );
  }
}
