import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/bento_card.dart';

/// Widget simulasi perubahan kondisi data kosong.
class InteractiveEmptyStatePreview extends StatefulWidget {
  const InteractiveEmptyStatePreview({super.key});

  @override
  State<InteractiveEmptyStatePreview> createState() =>
      _InteractiveEmptyStatePreviewState();
}

class _InteractiveEmptyStatePreviewState
    extends State<InteractiveEmptyStatePreview>
    with AutomaticKeepAliveClientMixin {
  // State ketersediaan data simulasi
  bool _hasData = false;

  // Mempertahankan state ketika halaman di-scroll
  @override
  bool get wantKeepAlive => true;

  // Menampilkan feedback kepada pengguna
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Menambahkan satu data pendapatan dummy
  void _addIncome() {
    if (_hasData) return;

    setState(() {
      _hasData = true;
    });

    _showMessage('Data pendapatan berhasil ditambahkan!');
  }

  // Mengembalikan kondisi menjadi data kosong
  void _resetData() {
    if (!_hasData) return;

    setState(() {
      _hasData = false;
    });

    _showMessage('Data simulasi berhasil direset.');
  }

  // Memblokir aksesibilitas widget selama animasi keluar
  Widget _buildTransitionChild(Widget child, {required bool isOutgoing}) {
    return ExcludeFocus(
      key: child.key,
      excluding: isOutgoing,
      child: ExcludeSemantics(
        excluding: isOutgoing,
        child: IgnorePointer(ignoring: isOutgoing, child: child),
      ),
    );
  }

  // Memisahkan widget aktif dan widget yang sedang keluar
  Widget _buildSwitcherLayout(
    Widget? currentChild,
    List<Widget> previousChildren,
  ) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Widget lama tetap dianimasikan tanpa interaksi
        for (final child in previousChildren)
          _buildTransitionChild(child, isOutgoing: true),

        // Widget aktif tetap dapat diakses pengguna
        if (currentChild != null)
          _buildTransitionChild(currentChild, isOutgoing: false),
      ],
    );
  }

  // Menampilkan kondisi ketika belum ada data
  Widget _buildEmptyState() {
    return AppEmptyState(
      title: 'Belum ada pendapatan',
      description: 'Mulai catat pendapatan order pertamamu.',
      icon: Icons.account_balance_wallet_outlined,
      actionLabel: 'Tambah Pendapatan',
      actionIcon: Icons.add_rounded,
      onAction: _addIncome,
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

  // Menampilkan kondisi ketika data tersedia
  Widget _buildDataAvailable(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final successColor = isDark
        ? AppColors.primaryLight
        : AppColors.primaryDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Ringkasan pendapatan simulasi
        const BentoCard(
          title: 'Total Pendapatan',
          value: 'Rp165.000',
          subtitle: 'Pendapatan hari ini',
          icon: Icons.account_balance_wallet_outlined,
          variant: BentoCardVariant.income,
          valueFontSize: 28,
          showArrow: false,
        ),

        AppSpacing.verticalMD,

        // Detail satu data pendapatan
        AppCard(
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          showBorder: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: AppRadius.radiusMD,
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),

                  AppSpacing.horizontalMD,

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pendapatan Order',
                          style: theme.textTheme.titleSmall,
                        ),

                        AppSpacing.verticalXS,

                        Text(
                          'Data simulasi RIDEON',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: successColor,
                    size: 22,
                  ),
                ],
              ),

              AppSpacing.verticalMD,

              const Divider(),

              AppSpacing.verticalSM,

              _buildIncomeRow(
                context,
                label: 'Pendapatan order',
                value: 'Rp150.000',
              ),

              AppSpacing.verticalSM,

              _buildIncomeRow(
                context,
                label: 'Tip customer',
                value: 'Rp15.000',
              ),

              AppSpacing.verticalSM,

              _buildIncomeRow(
                context,
                label: 'Total pendapatan',
                value: 'Rp165.000',
              ),
            ],
          ),
        ),

        AppSpacing.verticalMD,

        Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: successColor,
              size: 20,
            ),

            AppSpacing.horizontalSM,

            Expanded(
              child: Text(
                '1 data pendapatan tersedia',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: successColor,
                ),
              ),
            ),
          ],
        ),

        AppSpacing.verticalLG,

        // Tombol mengosongkan kembali data
        AppButton(
          label: 'Reset Data',
          icon: Icons.refresh_rounded,
          variant: AppButtonVariant.outlined,
          onPressed: _resetData,
        ),
      ],
    );
  }

  // Menampilkan status ketersediaan data
  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final statusColor = _hasData
        ? isDark
              ? AppColors.primaryLight
              : AppColors.primaryDark
        : theme.colorScheme.onSurfaceVariant;

    final backgroundColor = _hasData
        ? isDark
              ? AppColors.darkIncomeCard
              : AppColors.successContainer
        : theme.colorScheme.surfaceContainerHighest;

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
              Icon(
                _hasData
                    ? Icons.check_circle_outline_rounded
                    : Icons.info_outline_rounded,
                color: statusColor,
                size: 20,
              ),

              AppSpacing.horizontalSM,

              Expanded(
                child: Text(
                  _hasData ? 'Status: Data Available' : 'Status: Empty',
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
            'Jumlah data: ${_hasData ? 1 : 0}',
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
          Text('Interactive Empty State', style: theme.textTheme.titleMedium),

          AppSpacing.verticalXS,

          Text(
            'Simulasi perubahan kondisi data kosong '
            'menjadi data pendapatan tersedia.',
            style: theme.textTheme.bodySmall,
          ),

          AppSpacing.verticalLG,

          // Menjalankan animasi dengan semantic isolation
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            layoutBuilder: _buildSwitcherLayout,
            child: _hasData
                ? KeyedSubtree(
                    key: const ValueKey('income-available'),
                    child: _buildDataAvailable(context),
                  )
                : KeyedSubtree(
                    key: const ValueKey('income-empty'),
                    child: _buildEmptyState(),
                  ),
          ),

          AppSpacing.verticalLG,

          _buildStatus(context),
        ],
      ),
    );
  }
}
