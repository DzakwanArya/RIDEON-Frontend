import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import 'app_button.dart';

/// Variasi kondisi error aplikasi RIDEON.
enum AppErrorStateVariant {
  general,
  network,
  server,
  timeout,
  unauthorized,
  forbidden,
  notFound,
}

/// Komponen reusable untuk menampilkan kondisi error.
class AppErrorState extends StatelessWidget {
  final AppErrorStateVariant variant;

  final String? title;
  final String? description;

  final IconData? icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;

  final String? retryLabel;
  final IconData? retryIcon;
  final VoidCallback? onRetry;

  final bool isRetrying;
  final bool compact;

  final AppButtonVariant retryVariant;
  final EdgeInsetsGeometry padding;

  const AppErrorState({
    super.key,
    this.variant = AppErrorStateVariant.general,
    this.title,
    this.description,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.retryLabel,
    this.retryIcon,
    this.onRetry,
    this.isRetrying = false,
    this.compact = false,
    this.retryVariant = AppButtonVariant.primary,
    this.padding = AppSpacing.pageInsets,
  });

  // Menentukan judul berdasarkan jenis error
  String get _defaultTitle {
    switch (variant) {
      case AppErrorStateVariant.general:
        return 'Terjadi kesalahan';

      case AppErrorStateVariant.network:
        return 'Koneksi bermasalah';

      case AppErrorStateVariant.server:
        return 'Server sedang bermasalah';

      case AppErrorStateVariant.timeout:
        return 'Waktu koneksi habis';

      case AppErrorStateVariant.unauthorized:
        return 'Sesi tidak valid';

      case AppErrorStateVariant.forbidden:
        return 'Akses ditolak';

      case AppErrorStateVariant.notFound:
        return 'Data tidak ditemukan';
    }
  }

  // Menentukan pesan yang mudah dipahami pengguna
  String get _defaultDescription {
    switch (variant) {
      case AppErrorStateVariant.general:
        return 'Terjadi kesalahan yang tidak terduga. '
            'Silakan coba kembali.';

      case AppErrorStateVariant.network:
        return 'Periksa koneksi internet kamu, '
            'kemudian coba kembali.';

      case AppErrorStateVariant.server:
        return 'Layanan sedang mengalami gangguan. '
            'Silakan coba beberapa saat lagi.';

      case AppErrorStateVariant.timeout:
        return 'Server membutuhkan waktu terlalu lama '
            'untuk merespons.';

      case AppErrorStateVariant.unauthorized:
        return 'Silakan masuk kembali untuk '
            'melanjutkan aktivitas.';

      case AppErrorStateVariant.forbidden:
        return 'Kamu tidak memiliki izin untuk '
            'mengakses informasi ini.';

      case AppErrorStateVariant.notFound:
        return 'Data mungkin sudah dihapus '
            'atau tidak tersedia.';
    }
  }

  // Menentukan ikon berdasarkan jenis error
  IconData get _defaultIcon {
    switch (variant) {
      case AppErrorStateVariant.general:
        return Icons.error_outline_rounded;

      case AppErrorStateVariant.network:
        return Icons.wifi_off_rounded;

      case AppErrorStateVariant.server:
        return Icons.cloud_off_outlined;

      case AppErrorStateVariant.timeout:
        return Icons.timer_off_outlined;

      case AppErrorStateVariant.unauthorized:
        return Icons.lock_outline_rounded;

      case AppErrorStateVariant.forbidden:
        return Icons.gpp_bad_outlined;

      case AppErrorStateVariant.notFound:
        return Icons.search_off_rounded;
    }
  }

  // Menentukan label tombol aksi
  String get _defaultRetryLabel {
    if (variant == AppErrorStateVariant.unauthorized) {
      return 'Masuk Kembali';
    }

    return 'Coba Lagi';
  }

  // Menentukan ikon tombol aksi
  IconData get _defaultRetryIcon {
    if (variant == AppErrorStateVariant.unauthorized) {
      return Icons.login_rounded;
    }

    return Icons.refresh_rounded;
  }

  // Membuat ilustrasi error sesuai tema aplikasi
  Widget _buildIllustration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final double containerSize = compact ? 72 : 104;
    final double iconSize = compact ? 32 : 48;

    return Container(
      width: containerSize,
      height: containerSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: iconBackgroundColor ?? colorScheme.errorContainer,
        borderRadius: compact ? AppRadius.radiusLG : AppRadius.radiusXXL,
      ),
      child: Icon(
        icon ?? _defaultIcon,
        size: iconSize,
        color: iconColor ?? colorScheme.onErrorContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Menampilkan ilustrasi error
              _buildIllustration(context),

              SizedBox(height: compact ? AppSpacing.md : AppSpacing.xl),

              // Menampilkan judul error
              Text(
                title ?? _defaultTitle,
                textAlign: TextAlign.center,
                style: compact
                    ? theme.textTheme.titleMedium
                    : theme.textTheme.titleLarge,
              ),

              AppSpacing.verticalSM,

              // Menampilkan penjelasan error
              Text(
                description ?? _defaultDescription,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              // Menampilkan tombol jika callback tersedia
              if (onRetry != null) ...[
                SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xl),
                AppButton(
                  label: retryLabel ?? _defaultRetryLabel,
                  icon: retryIcon ?? _defaultRetryIcon,
                  variant: retryVariant,
                  isLoading: isRetrying,
                  loadingLabel: 'Memproses...',
                  fullWidth: false,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
