import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';

/// Variasi indikator loading aplikasi RIDEON.
enum AppLoadingVariant { circular, linear }

/// Komponen indikator loading reusable.
class AppLoading extends StatelessWidget {
  final String? message;
  final String? subtitle;

  final AppLoadingVariant variant;

  final double size;
  final double strokeWidth;
  final double? value;

  final Color? color;

  final EdgeInsetsGeometry padding;

  const AppLoading({
    super.key,
    this.message = 'Memuat data...',
    this.subtitle,
    this.variant = AppLoadingVariant.circular,
    this.size = 36,
    this.strokeWidth = 3,
    this.value,
    this.color,
    this.padding = AppSpacing.cardInsets,
  }) : assert(size > 0),
       assert(strokeWidth > 0),
       assert(value == null || (value >= 0 && value <= 1));

  // Menentukan warna indikator berdasarkan tema
  Color _indicatorColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return color ?? (isDark ? AppColors.primaryLight : AppColors.primaryDark);
  }

  // Menentukan label semantic indikator loading
  String get _semanticLabel => message ?? 'Memuat';

  // Memeriksa jenis progress loading
  bool get _isIndeterminate => value == null;

  // Membuat indikator sesuai variant
  Widget _buildIndicator(BuildContext context) {
    final theme = Theme.of(context);
    final indicatorColor = _indicatorColor(context);

    switch (variant) {
      case AppLoadingVariant.circular:
        return SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: value,
            strokeWidth: strokeWidth,
            color: indicatorColor,
            backgroundColor: theme.colorScheme.outlineVariant,
            semanticsLabel: _semanticLabel,
          ),
        );

      case AppLoadingVariant.linear:
        return LinearProgressIndicator(
          value: value,
          minHeight: strokeWidth,
          color: indicatorColor,
          backgroundColor: theme.colorScheme.outlineVariant,
          borderRadius: AppRadius.radiusFull,
          semanticsLabel: _semanticLabel,
        );
    }
  }

  // Mengaktifkan live region pada indeterminate loading
  Widget _buildAccessibleIndicator(BuildContext context) {
    final indicator = _buildIndicator(context);

    // Mempertahankan native semantics pada determinate progress
    if (!_isIndeterminate) {
      return indicator;
    }

    // Menggabungkan live region dengan semantic indikator
    return MergeSemantics(child: Semantics(liveRegion: true, child: indicator));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Menampilkan indikator loading yang accessible
          _buildAccessibleIndicator(context),

          // Mencegah duplikasi label tanpa mengubah tampilan
          if (message != null) ...[
            AppSpacing.verticalLG,
            ExcludeSemantics(
              child: Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],

          // Mempertahankan aksesibilitas informasi tambahan
          if (subtitle != null) ...[
            AppSpacing.verticalXS,
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Loading untuk satu halaman penuh.
class AppFullScreenLoading extends StatelessWidget {
  final String message;
  final String? subtitle;
  final bool showBrand;

  const AppFullScreenLoading({
    super.key,
    this.message = 'Memuat data...',
    this.subtitle = 'Mohon tunggu sebentar',
    this.showBrand = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Menggunakan warna brand dengan kontras yang lebih baik
    final brandColor = isDark ? AppColors.primaryLight : AppColors.primaryDark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: AppSpacing.pageInsets,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Menampilkan identitas aplikasi
                if (showBrand) ...[
                  Icon(Icons.two_wheeler_rounded, size: 64, color: brandColor),

                  AppSpacing.verticalMD,

                  Text('RIDEON', style: theme.textTheme.headlineLarge),

                  AppSpacing.verticalXS,

                  Text(
                    'Ride Smart, Earn More.',
                    style: theme.textTheme.bodyMedium,
                  ),

                  AppSpacing.verticalXL,
                ],

                // Menampilkan indikator loading
                AppLoading(
                  message: message,
                  subtitle: subtitle,
                  size: 42,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading overlay di atas konten aplikasi.
class AppLoadingOverlay extends StatefulWidget {
  final Widget child;
  final bool isLoading;

  final String message;
  final String? subtitle;

  const AppLoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.message = 'Memproses...',
    this.subtitle = 'Mohon tunggu sebentar',
  });

  @override
  State<AppLoadingOverlay> createState() => _AppLoadingOverlayState();
}

class _AppLoadingOverlayState extends State<AppLoadingOverlay> {
  // Menandai area fokus background overlay
  final FocusNode _backgroundFocusNode = FocusNode(
    debugLabel: 'AppLoadingOverlay Background',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // Menyimpan fokus sebelum loading dimulai
  FocusNode? _previousFocus;

  // Mencegah pemulihan fokus dari siklus loading yang sudah lama
  int _focusRevision = 0;

  // Memeriksa apakah focus node berasal dari background
  bool _isBackgroundFocus(FocusNode node) {
    return node.ancestors.contains(_backgroundFocusNode);
  }

  // Menyimpan fokus aktif sebelum background diblokir
  void _capturePreviousFocus() {
    final currentFocus = FocusManager.instance.primaryFocus;

    if (currentFocus == null || !_isBackgroundFocus(currentFocus)) {
      _previousFocus = null;
      return;
    }

    _previousFocus = currentFocus;
  }

  // Memulihkan fokus setelah background kembali aktif
  void _restorePreviousFocus() {
    final target = _previousFocus;
    final revision = _focusRevision;

    _previousFocus = null;

    if (target == null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Memastikan siklus loading masih sesuai
      if (!mounted || widget.isLoading || revision != _focusRevision) {
        return;
      }

      // Tidak mengambil fokus ketika route lain sedang aktif
      if (ModalRoute.of(context)?.isCurrent == false) {
        return;
      }

      // Memastikan target masih terpasang pada background
      if (target.context == null ||
          !_isBackgroundFocus(target) ||
          !target.canRequestFocus) {
        return;
      }

      // Menghindari pengambilan fokus dari komponen lain
      final currentFocus = FocusManager.instance.primaryFocus;

      if (currentFocus != null &&
          currentFocus != target &&
          currentFocus is! FocusScopeNode &&
          !_isBackgroundFocus(currentFocus)) {
        return;
      }

      // Mengembalikan fokus ke komponen sebelumnya
      target.requestFocus();
    });
  }

  @override
  void didUpdateWidget(covariant AppLoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Menyimpan fokus ketika loading mulai aktif
    if (!oldWidget.isLoading && widget.isLoading) {
      _focusRevision++;
      _capturePreviousFocus();
    }

    // Memulihkan fokus ketika loading selesai
    if (oldWidget.isLoading && !widget.isLoading) {
      _focusRevision++;
      _restorePreviousFocus();
    }
  }

  @override
  void dispose() {
    // Membatalkan pemulihan fokus yang masih tertunda
    _focusRevision++;
    _previousFocus = null;

    // Melepaskan focus node yang dimiliki overlay
    _backgroundFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        // Menandai background tanpa menambah focus stop
        Focus(
          focusNode: _backgroundFocusNode,
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,

          // Memblokir fokus dan semantic background
          child: ExcludeFocus(
            excluding: widget.isLoading,
            child: ExcludeSemantics(
              excluding: widget.isLoading,

              // Memblokir interaksi pointer selama loading
              child: AbsorbPointer(
                absorbing: widget.isLoading,
                child: widget.child,
              ),
            ),
          ),
        ),

        // Menampilkan overlay selama proses berlangsung
        if (widget.isLoading)
          Positioned.fill(
            child: Stack(
              children: [
                // Background overlay
                ModalBarrier(
                  dismissible: false,
                  color: AppColors.black.withValues(alpha: 0.55),
                ),

                // Kartu indikator loading
                Center(
                  child: Padding(
                    padding: AppSpacing.pageInsets,
                    child: Material(
                      color: theme.colorScheme.surface,
                      borderRadius: AppRadius.dialogRadius,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: AppLoading(
                            message: widget.message,
                            subtitle: widget.subtitle,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
