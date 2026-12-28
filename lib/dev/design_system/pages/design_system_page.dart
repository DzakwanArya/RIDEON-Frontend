import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/theme_provider.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/bento_card.dart';

import '../widgets/card_detail_preview.dart';
import '../widgets/color_swatch.dart';
import '../widgets/interactive_empty_state_preview.dart';
import '../widgets/interactive_form_preview.dart';
import '../widgets/interactive_retry_preview.dart';
import '../widgets/loading_overlay_preview.dart';
import '../widgets/preview_section.dart';
import '../widgets/radius_preview.dart';
import '../widgets/spacing_preview.dart';
import '../widgets/typography_preview.dart';

import 'full_screen_loading_preview_page.dart';

/// Halaman khusus preview design system RIDEON.
class DesignSystemPage extends StatefulWidget {
  const DesignSystemPage({super.key});

  @override
  State<DesignSystemPage> createState() => _DesignSystemPageState();
}

class _DesignSystemPageState extends State<DesignSystemPage> {
  // State simulasi tombol loading
  bool _isButtonLoading = false;

  // State simulasi full screen loading
  bool _isFullScreenLoading = false;
  String _fullScreenLoadingStatus = 'Ready';

  // State simulasi loading overlay
  bool _isOverlayLoading = false;

  LoadingOverlayPreviewStatus _overlayStatus =
      LoadingOverlayPreviewStatus.ready;

  int _overlaySuccessCount = 0;

  Timer? _overlayTimer;

  // Membatalkan timer ketika halaman dihapus
  @override
  void dispose() {
    _overlayTimer?.cancel();

    super.dispose();
  }

  // Menyimulasikan proses penyimpanan data
  Future<void> _simulateButtonLoading() async {
    if (_isButtonLoading) return;

    setState(() {
      _isButtonLoading = true;
    });

    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _isButtonLoading = false;
    });

    _showMessage(context, 'Simulasi penyimpanan berhasil!');
  }

  // Membuka halaman simulasi full screen loading
  Future<void> _simulateFullScreenLoading() async {
    if (_isFullScreenLoading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isFullScreenLoading = true;
      _fullScreenLoadingStatus = 'Processing';
    });

    bool? result;

    try {
      result = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (context) {
            return const FullScreenLoadingPreviewPage();
          },
        ),
      );
    } finally {
      // Mengembalikan state setelah halaman ditutup
      if (mounted) {
        setState(() {
          _isFullScreenLoading = false;

          _fullScreenLoadingStatus = result == true
              ? 'Loading selesai'
              : 'Loading dibatalkan';
        });
      }
    }

    if (!mounted) return;

    _showMessage(
      context,
      result == true
          ? 'Simulasi full screen loading berhasil!'
          : 'Simulasi full screen loading dibatalkan.',
    );
  }

  // Menjalankan simulasi loading overlay
  void _simulateLoadingOverlay() {
    // Mencegah proses penyimpanan ganda
    if (_isOverlayLoading) return;

    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    _overlayTimer?.cancel();

    setState(() {
      _isOverlayLoading = true;
      _overlayStatus = LoadingOverlayPreviewStatus.processing;
    });

    // Menyimulasikan penyimpanan selama 3 detik
    _overlayTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      setState(() {
        _isOverlayLoading = false;

        _overlayStatus = LoadingOverlayPreviewStatus.completed;

        _overlaySuccessCount++;
      });

      _overlayTimer = null;

      _showMessage(context, 'Simulasi penyimpanan berhasil!');
    });
  }

  // Mereset status dan jumlah simulasi overlay
  void _resetLoadingOverlay() {
    if (_isOverlayLoading) return;

    _overlayTimer?.cancel();
    _overlayTimer = null;

    setState(() {
      _overlayStatus = LoadingOverlayPreviewStatus.ready;

      _overlaySuccessCount = 0;
    });

    _showMessage(context, 'Simulasi loading overlay berhasil direset.');
  }

  // Menampilkan pesan simulasi interaksi
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Menyesuaikan warna detail dengan tema aktif
  Color _detailColor(
    BuildContext context, {
    required Color light,
    required Color dark,
  }) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  // Membuka detail kendaraan
  Future<void> _showVehicleDetail(BuildContext context) {
    return CardDetailPreview.show(
      context,
      title: 'Detail Kendaraan',
      value: 'Honda Beat',
      subtitle: 'Kendaraan utama',
      icon: Icons.two_wheeler_rounded,
      accentColor: _detailColor(
        context,
        light: AppColors.primaryDark,
        dark: AppColors.primaryLight,
      ),
      items: const [
        CardDetailItem(label: 'Nama kendaraan', value: 'Honda Beat'),
        CardDetailItem(label: 'Jenis kendaraan', value: 'Motor Matic'),
        CardDetailItem(label: 'Tahun kendaraan', value: '2023'),
        CardDetailItem(label: 'Interval service', value: '3 Bulan'),
        CardDetailItem(
          label: 'Status kendaraan',
          value: 'Aktif',
          isHighlighted: true,
        ),
      ],
    );
  }

  // Membuka detail pendapatan bersih
  Future<void> _showBalanceDetail(BuildContext context) {
    return CardDetailPreview.show(
      context,
      title: 'Pendapatan Bersih',
      value: 'Rp130.000',
      subtitle: 'Ringkasan keuangan hari ini',
      icon: Icons.account_balance_wallet_outlined,
      accentColor: _detailColor(
        context,
        light: AppColors.primaryDark,
        dark: AppColors.primaryLight,
      ),
      items: const [
        CardDetailItem(label: 'Pendapatan order', value: 'Rp150.000'),
        CardDetailItem(label: 'Tip customer', value: 'Rp15.000'),
        CardDetailItem(label: 'Total pendapatan', value: 'Rp165.000'),
        CardDetailItem(label: 'Pengeluaran', value: '-Rp35.000'),
        CardDetailItem(
          label: 'Pendapatan bersih',
          value: 'Rp130.000',
          isHighlighted: true,
        ),
      ],
    );
  }

  // Membuka detail pendapatan order
  Future<void> _showIncomeDetail(BuildContext context) {
    return CardDetailPreview.show(
      context,
      title: 'Detail Pendapatan',
      value: 'Rp150.000',
      subtitle: 'Pendapatan order hari ini',
      icon: Icons.trending_up_rounded,
      accentColor: _detailColor(
        context,
        light: AppColors.primaryDark,
        dark: AppColors.primaryLight,
      ),
      items: const [
        CardDetailItem(label: 'ShopeeFood', value: 'Rp100.000'),
        CardDetailItem(label: 'GoFood', value: 'Rp50.000'),
        CardDetailItem(
          label: 'Total pendapatan order',
          value: 'Rp150.000',
          isHighlighted: true,
        ),
      ],
    );
  }

  // Membuka detail pengeluaran
  Future<void> _showExpenseDetail(BuildContext context) {
    return CardDetailPreview.show(
      context,
      title: 'Detail Pengeluaran',
      value: 'Rp35.000',
      subtitle: 'Pengeluaran operasional hari ini',
      icon: Icons.trending_down_rounded,
      accentColor: _detailColor(
        context,
        light: AppColors.secondaryDark,
        dark: AppColors.secondary,
      ),
      items: const [
        CardDetailItem(label: 'Bensin', value: 'Rp25.000'),
        CardDetailItem(label: 'Parkir', value: 'Rp5.000'),
        CardDetailItem(label: 'Makan', value: 'Rp5.000'),
        CardDetailItem(
          label: 'Total pengeluaran',
          value: 'Rp35.000',
          isHighlighted: true,
        ),
      ],
    );
  }

  // Membuka detail tip customer
  Future<void> _showTipDetail(BuildContext context) {
    return CardDetailPreview.show(
      context,
      title: 'Detail Tip Customer',
      value: 'Rp15.000',
      subtitle: 'Tip customer hari ini',
      icon: Icons.card_giftcard_rounded,
      accentColor: _detailColor(
        context,
        light: const Color(0xFF0F766E),
        dark: const Color(0xFF5EEAD4),
      ),
      items: const [
        CardDetailItem(label: 'Tip tunai', value: 'Rp10.000'),
        CardDetailItem(label: 'Tip digital', value: 'Rp5.000'),
        CardDetailItem(
          label: 'Total tip',
          value: 'Rp15.000',
          isHighlighted: true,
        ),
      ],
    );
  }

  // Membuka detail jadwal service berbasis tanggal
  Future<void> _showServiceDetail(BuildContext context) {
    return CardDetailPreview.show(
      context,
      title: 'Service Reminder',
      value: '7 Hari',
      subtitle: 'Menuju jadwal service berikutnya',
      icon: Icons.build_outlined,
      accentColor: _detailColor(
        context,
        light: const Color(0xFFB45309),
        dark: const Color(0xFFFCD34D),
      ),
      items: const [
        CardDetailItem(label: 'Kendaraan', value: 'Honda Beat'),
        CardDetailItem(label: 'Service terakhir', value: '30 September 2026'),
        CardDetailItem(label: 'Interval service', value: '3 Bulan'),
        CardDetailItem(label: 'Service berikutnya', value: '30 Desember 2026'),
        CardDetailItem(label: 'Tanggal simulasi', value: '23 Desember 2026'),
        CardDetailItem(
          label: 'Sisa waktu',
          value: '7 Hari',
          isHighlighted: true,
        ),
        CardDetailItem(
          label: 'Status',
          value: 'Segera service',
          isHighlighted: true,
        ),
      ],
    );
  }

  // Membuat identitas aplikasi
  Widget _buildBrandIdentity(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: const BoxDecoration(
        gradient: AppColors.balanceGradient,
        borderRadius: AppRadius.bentoRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.two_wheeler_rounded,
            size: 56,
            color: AppColors.primaryLight,
          ),

          AppSpacing.verticalLG,

          Text('RIDEON', style: AppTypography.brand(color: AppColors.white)),

          AppSpacing.verticalXS,

          Text(
            'Ride Smart, Earn More.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.primaryLight,
            ),
          ),

          AppSpacing.verticalXL,

          const Divider(color: Color(0x40FFFFFF)),

          AppSpacing.verticalMD,

          Text(
            'Design System v1.0',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.white,
            ),
          ),

          AppSpacing.verticalXS,

          Text(
            'Development Preview',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.primaryLight,
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan brand, semantic, dan financial colors
  Widget _buildColorPalette(BuildContext context) {
    final theme = Theme.of(context);

    final colors = <String, Color>{
      'Primary': AppColors.primary,
      'Primary Light': AppColors.primaryLight,
      'Primary Dark': AppColors.primaryDark,
      'Secondary': AppColors.secondary,
      'Secondary Light': AppColors.secondaryLight,
      'Secondary Dark': AppColors.secondaryDark,
      'Success': AppColors.success,
      'Error': AppColors.error,
      'Warning': AppColors.warning,
      'Info': AppColors.info,
      'Income': AppColors.income,
      'Expense': AppColors.expense,
      'Tip': AppColors.tip,
      'Net Income': AppColors.netIncome,
      'Service': AppColors.service,
      'Background': theme.scaffoldBackgroundColor,
      'Surface': theme.colorScheme.surface,
      'Text Primary': theme.colorScheme.onSurface,
      'Text Secondary': theme.colorScheme.onSurfaceVariant,
      'Border': theme.colorScheme.outlineVariant,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        // Menyesuaikan jumlah kolom dengan lebar layar
        final columns = constraints.maxWidth >= 600 ? 4 : 2;

        final itemWidth =
            (constraints.maxWidth - (columns - 1) * AppSpacing.md) / columns;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final entry in colors.entries)
              SizedBox(
                width: itemWidth,
                child: ColorSwatchPreview(name: entry.key, color: entry.value),
              ),
          ],
        );
      },
    );
  }

  // Menampilkan seluruh variasi dan interaksi AppButton
  Widget _buildButtons(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Button Variants', style: theme.textTheme.titleMedium),

          AppSpacing.verticalLG,

          AppButton(
            label: 'Primary Button',
            icon: Icons.add_rounded,
            onPressed: () {
              _showMessage(context, 'Primary Button ditekan');
            },
          ),

          AppSpacing.verticalMD,

          AppButton(
            label: 'Secondary Button',
            variant: AppButtonVariant.secondary,
            onPressed: () {
              _showMessage(context, 'Secondary Button ditekan');
            },
          ),

          AppSpacing.verticalMD,

          AppButton(
            label: 'Outlined Button',
            variant: AppButtonVariant.outlined,
            onPressed: () {
              _showMessage(context, 'Outlined Button ditekan');
            },
          ),

          AppSpacing.verticalMD,

          AppButton(
            label: 'Text Button',
            variant: AppButtonVariant.text,
            onPressed: () {
              _showMessage(context, 'Text Button ditekan');
            },
          ),

          AppSpacing.verticalMD,

          AppButton(
            label: 'Danger Button',
            variant: AppButtonVariant.danger,
            icon: Icons.delete_outline_rounded,
            onPressed: () {
              _showMessage(context, 'Danger Button ditekan');
            },
          ),

          AppSpacing.verticalXL,

          const Divider(),

          AppSpacing.verticalLG,

          Text('Button States', style: theme.textTheme.titleMedium),

          AppSpacing.verticalLG,

          // Preview tombol disabled
          const AppButton(
            label: 'Disabled Button',
            isDisabled: true,
            onPressed: null,
          ),

          AppSpacing.verticalXL,

          const Divider(),

          AppSpacing.verticalLG,

          Text('Interactive Loading', style: theme.textTheme.titleMedium),

          AppSpacing.verticalXS,

          Text(
            'Simulasi penyimpanan pendapatan selama 2 detik.',
            style: theme.textTheme.bodySmall,
          ),

          AppSpacing.verticalLG,

          // Tombol dengan loading state dinamis
          AppButton(
            label: 'Simpan Pendapatan',
            icon: Icons.save_outlined,
            isLoading: _isButtonLoading,
            loadingLabel: 'Menyimpan...',
            onPressed: _simulateButtonLoading,
          ),

          AppSpacing.verticalMD,

          // Informasi status proses
          Container(
            padding: AppSpacing.cardInsets,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: AppRadius.radiusMD,
            ),
            child: Row(
              children: [
                Icon(
                  _isButtonLoading
                      ? Icons.sync_rounded
                      : Icons.check_circle_outline_rounded,
                  color: _isButtonLoading
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.brightness == Brightness.dark
                      ? AppColors.primaryLight
                      : AppColors.primaryDark,
                  size: 20,
                ),

                AppSpacing.horizontalSM,

                Expanded(
                  child: Text(
                    _isButtonLoading ? 'Status: Processing' : 'Status: Ready',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan interactive form dan variasi input field
  Widget _buildTextFields(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const InteractiveFormPreview(),

        AppSpacing.verticalLG,

        // Preview kondisi khusus input field
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Additional Input States',
                style: theme.textTheme.titleMedium,
              ),

              AppSpacing.verticalXS,

              Text(
                'Variasi kondisi error, disabled, dan read only.',
                style: theme.textTheme.bodySmall,
              ),

              AppSpacing.verticalLG,

              const AppTextField(
                label: 'Error State',
                hint: 'Masukkan email',
                errorText: 'Email wajib diisi',
              ),

              AppSpacing.verticalLG,

              const AppTextField(
                label: 'Disabled Field',
                hint: 'Tidak dapat diubah',
                enabled: false,
              ),

              AppSpacing.verticalLG,

              const AppTextField(
                label: 'Read Only',
                hint: 'Field hanya dapat dibaca',
                readOnly: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Menampilkan variasi dan interaksi AppCard
  Widget _buildCards(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppCard(
          child: Text('Standard Card — menggunakan warna tema aktif.'),
        ),

        AppSpacing.verticalMD,

        const AppCard(
          showShadow: true,
          child: Text('Shadow Card — menggunakan AppElevation.'),
        ),

        AppSpacing.verticalLG,

        Text('Interactive Card', style: theme.textTheme.titleMedium),

        AppSpacing.verticalXS,

        Text(
          'Tekan kartu kendaraan untuk melihat detail informasi.',
          style: theme.textTheme.bodySmall,
        ),

        AppSpacing.verticalMD,

        // Kartu kendaraan dengan modal detail
        AppCard(
          onTap: () {
            _showVehicleDetail(context);
          },
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: AppRadius.radiusLG,
                ),
                child: Icon(
                  Icons.two_wheeler_rounded,
                  size: 32,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),

              AppSpacing.horizontalMD,

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Honda Beat', style: theme.textTheme.titleMedium),

                    AppSpacing.verticalXS,

                    Text('Kendaraan utama', style: theme.textTheme.bodySmall),

                    AppSpacing.verticalXS,

                    Text(
                      'Lihat detail kendaraan',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: _detailColor(
                          context,
                          light: AppColors.primaryDark,
                          dark: AppColors.primaryLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
    );
  }

  // Menampilkan seluruh variasi dan interaksi BentoCard
  Widget _buildBentoCards(BuildContext context) {
    final theme = Theme.of(context);

    final cards = [
      BentoCard(
        title: 'Pendapatan',
        value: 'Rp150.000',
        subtitle: 'Order hari ini',
        icon: Icons.trending_up_rounded,
        variant: BentoCardVariant.income,
        valueFontSize: 18,
        onTap: () {
          _showIncomeDetail(context);
        },
      ),

      BentoCard(
        title: 'Pengeluaran',
        value: 'Rp35.000',
        subtitle: 'Operasional',
        icon: Icons.trending_down_rounded,
        variant: BentoCardVariant.expense,
        valueFontSize: 18,
        onTap: () {
          _showExpenseDetail(context);
        },
      ),

      BentoCard(
        title: 'Tip Customer',
        value: 'Rp15.000',
        subtitle: 'Tip hari ini',
        icon: Icons.card_giftcard_rounded,
        variant: BentoCardVariant.tip,
        valueFontSize: 18,
        onTap: () {
          _showTipDetail(context);
        },
      ),

      BentoCard(
        title: 'Service Motor',
        value: '7 Hari',
        subtitle: 'Menuju jadwal service',
        icon: Icons.build_outlined,
        variant: BentoCardVariant.service,
        valueFontSize: 18,
        onTap: () {
          _showServiceDetail(context);
        },
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Interactive Bento Cards', style: theme.textTheme.titleMedium),

        AppSpacing.verticalXS,

        Text(
          'Tekan setiap kartu untuk melihat rincian informasi.',
          style: theme.textTheme.bodySmall,
        ),

        AppSpacing.verticalLG,

        // Kartu saldo utama dengan modal detail
        BentoCard(
          title: 'Pendapatan Bersih',
          value: 'Rp130.000',
          subtitle: 'Hari ini',
          icon: Icons.account_balance_wallet_outlined,
          variant: BentoCardVariant.balance,
          valueFontSize: 32,
          padding: const EdgeInsets.all(AppSpacing.xl),
          onTap: () {
            _showBalanceDetail(context);
          },
        ),

        AppSpacing.verticalMD,

        // Grid kartu keuangan dan service
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 320 ? 2 : 1;

            final itemWidth =
                (constraints.maxWidth - (columns - 1) * AppSpacing.md) /
                columns;

            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final card in cards)
                  SizedBox(width: itemWidth, child: card),
              ],
            );
          },
        ),

        AppSpacing.verticalMD,

        // Kartu neutral dengan detail kendaraan
        BentoCard(
          title: 'Kendaraan Utama',
          value: 'Honda Beat',
          subtitle: 'Motor operasional',
          icon: Icons.two_wheeler_rounded,
          variant: BentoCardVariant.neutral,
          onTap: () {
            _showVehicleDetail(context);
          },
        ),
      ],
    );
  }

  // Menampilkan status simulasi full screen loading
  Widget _buildFullScreenLoadingStatus(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isCancelled = _fullScreenLoadingStatus == 'Loading dibatalkan';

    final isCompleted = _fullScreenLoadingStatus == 'Loading selesai';

    final Color statusColor;
    final IconData statusIcon;

    if (_isFullScreenLoading) {
      statusColor = theme.colorScheme.onSurfaceVariant;
      statusIcon = Icons.sync_rounded;
    } else if (isCancelled) {
      statusColor = isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);

      statusIcon = Icons.info_outline_rounded;
    } else {
      statusColor = isDark ? AppColors.primaryLight : AppColors.primaryDark;

      statusIcon = Icons.check_circle_outline_rounded;
    }

    return Container(
      width: double.infinity,
      padding: AppSpacing.cardInsets,
      decoration: BoxDecoration(
        color: isCompleted
            ? isDark
                  ? AppColors.darkIncomeCard
                  : AppColors.successContainer
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.radiusMD,
      ),
      child: Row(
        children: [
          Icon(statusIcon, size: 20, color: statusColor),

          AppSpacing.horizontalSM,

          Expanded(
            child: Text(
              'Status: $_fullScreenLoadingStatus',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan seluruh variasi loading
  Widget _buildLoading(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Preview indikator loading
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Loading Variants', style: theme.textTheme.titleMedium),

              AppSpacing.verticalLG,

              const AppLoading(
                message: 'Memuat data...',
                subtitle: 'Circular loading',
              ),

              const Divider(),

              const AppLoading(
                variant: AppLoadingVariant.linear,
                message: 'Mengambil laporan...',
                strokeWidth: 4,
              ),

              const Divider(),

              const AppLoading(
                variant: AppLoadingVariant.linear,
                message: 'Mengunduh laporan... 65%',
                value: 0.65,
                strokeWidth: 4,
              ),
            ],
          ),
        ),

        AppSpacing.verticalLG,

        // Preview full screen loading interaktif
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Full Screen Loading', style: theme.textTheme.titleMedium),

              AppSpacing.verticalXS,

              Text(
                'Simulasi proses loading satu layar penuh '
                'selama 3 detik.',
                style: theme.textTheme.bodySmall,
              ),

              AppSpacing.verticalLG,

              Container(
                padding: AppSpacing.cardInsets,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: AppRadius.radiusMD,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: theme.colorScheme.onPrimaryContainer,
                      size: 22,
                    ),

                    AppSpacing.horizontalMD,

                    Expanded(
                      child: Text(
                        'Halaman loading akan menampilkan '
                        'branding RIDEON dan kembali secara '
                        'otomatis setelah proses selesai.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              AppSpacing.verticalLG,

              AppButton(
                label: 'Simulasi Full Screen Loading',
                icon: Icons.hourglass_top_rounded,
                isLoading: _isFullScreenLoading,
                loadingLabel: 'Memuat...',
                onPressed: _simulateFullScreenLoading,
              ),

              AppSpacing.verticalMD,

              _buildFullScreenLoadingStatus(context),
            ],
          ),
        ),

        AppSpacing.verticalLG,

        // Preview loading overlay interaktif
        LoadingOverlayPreview(
          isLoading: _isOverlayLoading,
          status: _overlayStatus,
          successCount: _overlaySuccessCount,
          onSimulate: _simulateLoadingOverlay,
          onReset: _resetLoadingOverlay,
        ),
      ],
    );
  }

  // Menampilkan empty state interaktif dan compact state
  Widget _buildEmptyStates(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Simulasi perubahan data kosong menjadi tersedia
        const InteractiveEmptyStatePreview(),

        AppSpacing.verticalXL,

        Text('Additional Empty States', style: theme.textTheme.titleMedium),

        AppSpacing.verticalXS,

        Text(
          'Variasi tampilan data kosong lainnya.',
          style: theme.textTheme.bodySmall,
        ),

        AppSpacing.verticalMD,

        // Preview kondisi hasil pencarian kosong
        const AppCard(
          child: AppEmptyState(
            title: 'Data tidak ditemukan',
            description: 'Coba gunakan kata kunci yang berbeda.',
            icon: Icons.search_off_rounded,
            compact: true,
          ),
        ),
      ],
    );
  }

  // Menampilkan retry interaktif dan seluruh variasi error
  Widget _buildErrorStates(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Simulasi error, retry loading, dan success
        const InteractiveRetryPreview(),

        AppSpacing.verticalXL,

        Text('Additional Error States', style: theme.textTheme.titleMedium),

        AppSpacing.verticalXS,

        Text(
          'Seluruh variasi error yang tersedia '
          'pada reusable component.',
          style: theme.textTheme.bodySmall,
        ),

        AppSpacing.verticalLG,

        // Preview seluruh varian AppErrorState
        for (final variant in AppErrorStateVariant.values) ...[
          AppCard(
            child: AppErrorState(
              variant: variant,
              compact: true,
              onRetry:
                  variant == AppErrorStateVariant.forbidden ||
                      variant == AppErrorStateVariant.notFound
                  ? null
                  : () {
                      _showMessage(context, 'Simulasi aksi ${variant.name}');
                    },
            ),
          ),

          AppSpacing.verticalMD,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = context.watch<ThemeProvider>();

    // Mencegah navigasi kembali selama overlay aktif
    return PopScope(
      canPop: !_isOverlayLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Design System'),
          centerTitle: true,

          // Menonaktifkan tombol kembali selama loading
          automaticallyImplyLeading: !_isOverlayLoading,

          actions: [
            // Menonaktifkan perubahan tema selama loading
            PopupMenuButton<ThemeMode>(
              enabled: !_isOverlayLoading,
              icon: const Icon(Icons.brightness_6_outlined),
              tooltip: 'Ubah tema',
              initialValue: themeProvider.themeMode,
              onSelected: (mode) async {
                await themeProvider.setThemeMode(mode);
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: ThemeMode.light,
                  child: Text('Light Mode'),
                ),
                PopupMenuItem(value: ThemeMode.dark, child: Text('Dark Mode')),
                PopupMenuItem(
                  value: ThemeMode.system,
                  child: Text('System Mode'),
                ),
              ],
            ),
          ],
        ),

        // Overlay membungkus seluruh konten halaman
        body: AppLoadingOverlay(
          isLoading: _isOverlayLoading,
          message: 'Menyimpan data...',
          subtitle: 'Mohon tunggu sebentar',
          child: SafeArea(
            child: ListView(
              padding: AppSpacing.pageInsets,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                PreviewSection(
                  number: '01',
                  title: 'Brand Identity',
                  description: 'Identitas visual aplikasi RIDEON.',
                  child: _buildBrandIdentity(context),
                ),

                PreviewSection(
                  number: '02',
                  title: 'Color Palette',
                  description: 'Brand, semantic, dan financial colors.',
                  child: _buildColorPalette(context),
                ),

                const PreviewSection(
                  number: '03',
                  title: 'Typography',
                  description: 'Font dan text style aplikasi.',
                  child: TypographyPreview(),
                ),

                const PreviewSection(
                  number: '04',
                  title: 'Spacing',
                  description: 'Skala jarak antar-elemen UI.',
                  child: SpacingPreview(),
                ),

                const PreviewSection(
                  number: '05',
                  title: 'Radius & Elevation',
                  description: 'Sudut komponen dan efek shadow.',
                  child: RadiusPreview(),
                ),

                PreviewSection(
                  number: '06',
                  title: 'AppButton',
                  description: 'Variasi tombol dan button state.',
                  child: _buildButtons(context),
                ),

                PreviewSection(
                  number: '07',
                  title: 'AppTextField',
                  description: 'Variasi input dan validasi form interaktif.',
                  child: _buildTextFields(context),
                ),

                PreviewSection(
                  number: '08',
                  title: 'AppCard',
                  description: 'Standard card dan interaksi detail kendaraan.',
                  child: _buildCards(context),
                ),

                PreviewSection(
                  number: '09',
                  title: 'BentoCard',
                  description: 'Kartu Bento UI dengan detail informasi.',
                  child: _buildBentoCards(context),
                ),

                PreviewSection(
                  number: '10',
                  title: 'AppLoading',
                  description:
                      'Indikator proses, full screen loading, '
                      'dan loading overlay.',
                  child: _buildLoading(context),
                ),

                // Preview perubahan kondisi data kosong
                PreviewSection(
                  number: '11',
                  title: 'AppEmptyState',
                  description:
                      'Tampilan data kosong dan simulasi '
                      'penambahan data pendapatan.',
                  child: _buildEmptyStates(context),
                ),

                // Preview pemulihan data setelah error
                PreviewSection(
                  number: '12',
                  title: 'AppErrorState',
                  description:
                      'Variasi error, retry loading, '
                      'dan pemulihan data.',
                  child: _buildErrorStates(context),
                ),

                const Divider(),

                AppSpacing.verticalLG,

                // Footer halaman preview
                Text(
                  'RIDEON Design System v1.0',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),

                AppSpacing.verticalXS,

                Text(
                  'Development Preview Only',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),

                AppSpacing.verticalXL,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
