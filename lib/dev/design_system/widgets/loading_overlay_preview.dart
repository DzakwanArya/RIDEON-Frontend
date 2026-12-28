import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

// Status simulasi loading overlay
enum LoadingOverlayPreviewStatus { ready, processing, completed }

/// Widget khusus preview simulasi loading overlay.
class LoadingOverlayPreview extends StatelessWidget {
  final bool isLoading;
  final LoadingOverlayPreviewStatus status;
  final int successCount;
  final VoidCallback onSimulate;
  final VoidCallback onReset;

  const LoadingOverlayPreview({
    super.key,
    required this.isLoading,
    required this.status,
    required this.successCount,
    required this.onSimulate,
    required this.onReset,
  });

  // Memeriksa apakah proses penyimpanan telah selesai
  bool get _isCompleted => status == LoadingOverlayPreviewStatus.completed;

  // Menampilkan ringkasan pendapatan dummy
  Widget _buildIncomeSummary(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final accentColor = isDark ? AppColors.primaryLight : AppColors.primaryDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkIncomeCard : AppColors.lightIncomeCard,
        borderRadius: AppRadius.bentoRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            color: accentColor,
            size: 32,
          ),

          AppSpacing.verticalMD,

          Text(
            'Total Pendapatan',
            style: theme.textTheme.bodyMedium?.copyWith(color: accentColor),
          ),

          AppSpacing.verticalXS,

          Text(
            'Rp165.000',
            style: AppTypography.currency(fontSize: 28, color: accentColor),
          ),

          AppSpacing.verticalLG,

          const Divider(),

          AppSpacing.verticalSM,

          _buildIncomeRow(
            context,
            label: 'Pendapatan order',
            value: 'Rp150.000',
          ),

          AppSpacing.verticalSM,

          _buildIncomeRow(context, label: 'Tip customer', value: 'Rp15.000'),
        ],
      ),
    );
  }

  // Menampilkan rincian nominal pendapatan
  Widget _buildIncomeRow(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodySmall)),

        AppSpacing.horizontalSM,

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Menampilkan pesan status dengan semantic boundary
  Widget _buildAccessibleStatusMessage(
    BuildContext context, {
    required String message,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      liveRegion: _isCompleted,
      label: message,

      // Mencegah duplikasi pesan pada semantic tree
      child: ExcludeSemantics(
        child: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Menampilkan status proses penyimpanan
  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final successColor = isDark
        ? AppColors.primaryLight
        : AppColors.primaryDark;

    final Color statusColor;
    final Color backgroundColor;
    final IconData statusIcon;
    final String statusMessage;

    switch (status) {
      case LoadingOverlayPreviewStatus.ready:
        statusColor = theme.colorScheme.onSurfaceVariant;
        backgroundColor = theme.colorScheme.surfaceContainerHighest;
        statusIcon = Icons.info_outline_rounded;
        statusMessage = 'Status: Ready';
        break;

      case LoadingOverlayPreviewStatus.processing:
        statusColor = theme.colorScheme.onSurfaceVariant;
        backgroundColor = theme.colorScheme.surfaceContainerHighest;
        statusIcon = Icons.sync_rounded;
        statusMessage = 'Status: Processing';
        break;

      case LoadingOverlayPreviewStatus.completed:
        statusColor = successColor;
        backgroundColor = isDark
            ? AppColors.darkIncomeCard
            : AppColors.successContainer;
        statusIcon = Icons.check_circle_outline_rounded;
        statusMessage = 'Status: Penyimpanan berhasil';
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
              // Ikon dekoratif tidak memerlukan semantic label
              ExcludeSemantics(
                child: Icon(statusIcon, size: 20, color: statusColor),
              ),

              AppSpacing.horizontalSM,

              // Mengisolasi pesan dan mengumumkan status selesai
              Expanded(
                child: _buildAccessibleStatusMessage(
                  context,
                  message: statusMessage,
                  color: statusColor,
                ),
              ),
            ],
          ),

          AppSpacing.verticalSM,

          // Mempertahankan aksesibilitas jumlah simulasi
          Text(
            'Simulasi berhasil: $successCount kali',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // Menampilkan informasi cara kerja overlay
  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: AppSpacing.cardInsets,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.radiusMD,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_outlined,
            size: 24,
            color: theme.colorScheme.onSurfaceVariant,
          ),

          AppSpacing.horizontalMD,

          Expanded(
            child: Text(
              'Seluruh interaksi halaman diblokir selama '
              'proses penyimpanan berlangsung untuk '
              'mencegah duplicate submission.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Loading Overlay', style: theme.textTheme.titleMedium),

          AppSpacing.verticalXS,

          Text(
            'Simulasi penyimpanan pendapatan selama '
            '3 detik tanpa berpindah halaman.',
            style: theme.textTheme.bodySmall,
          ),

          AppSpacing.verticalLG,

          // Ringkasan data simulasi
          _buildIncomeSummary(context),

          AppSpacing.verticalLG,

          _buildInformation(context),

          AppSpacing.verticalLG,

          // Tombol memulai simulasi overlay
          AppButton(
            label: 'Simulasi Loading Overlay',
            icon: Icons.save_outlined,
            isLoading: isLoading,
            loadingLabel: 'Menyimpan...',
            onPressed: isLoading ? null : onSimulate,
          ),

          AppSpacing.verticalMD,

          // Tombol mereset status simulasi
          AppButton(
            label: 'Reset Simulasi',
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.outlined,
            isDisabled: isLoading,
            onPressed: isLoading ? null : onReset,
          ),

          AppSpacing.verticalMD,

          _buildStatus(context),
        ],
      ),
    );
  }
}
