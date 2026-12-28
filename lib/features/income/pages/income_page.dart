import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';
import '../models/income_model.dart';
import '../providers/income_provider.dart';
import '../widgets/income_transaction_card.dart';
import 'income_form_page.dart';

enum _IncomeFilter {
  today,
  all,
}

class IncomePage extends StatefulWidget {
  const IncomePage({super.key});

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> {
  _IncomeFilter _filter = _IncomeFilter.all;

  String _currency(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(amount);
  }

  // Membuka form tambah atau edit.
  Future<void> _openForm(
    BuildContext context,
    IncomeProvider provider, {
    IncomeModel? income,
  }) async {
    final success = await Navigator.of(
      context,
      rootNavigator: true,
    ).push<bool>(
      MaterialPageRoute(
        builder: (context) => IncomeFormPage(
          provider: provider,
          income: income,
        ),
      ),
    );

    if (!mounted || success != true) return;

    ScaffoldMessenger.of(this.context).showSnackBar(
      SnackBar(
        content: Text(
          income == null
              ? 'Pendapatan berhasil ditambahkan.'
              : 'Pendapatan berhasil diperbarui.',
        ),
      ),
    );
  }

  // Konfirmasi sebelum menghapus transaksi.
  Future<void> _deleteIncome(
    IncomeProvider provider,
    IncomeModel income,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus pendapatan?'),
          content: Text(
            'Transaksi ${income.platform} sebesar '
            '${_currency(income.total)} akan dihapus.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                'Hapus',
                style: TextStyle(
                  color: Theme.of(dialogContext)
                      .colorScheme.error,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final success = await provider.deleteIncome(income.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Pendapatan berhasil dihapus.'
              : provider.error ?? 'Gagal menghapus pendapatan.',
        ),
      ),
    );
  }

  // Ringkasan pendapatan harian.
  Widget _buildSummary(IncomeProvider provider) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF14532D),
            Color(0xFF166534),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Total pemasukan hari ini',
                  style: TextStyle(
                    color: Color(0xFFBBF7D0),
                  ),
                ),
              ),
              Icon(
                Icons.trending_up_rounded,
                color: Color(0xFF86EFAC),
                size: 28,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _currency(provider.todayTotal),
            style: theme.textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${provider.todayTransactions.length} transaksi',
            style: const TextStyle(
              color: Color(0xFFBBF7D0),
            ),
          ),
          const SizedBox(height: 16),
          Divider(
            color: Colors.white.withValues(alpha: 0.20),
          ),
          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              final order = _summaryItem(
                'Pendapatan order',
                provider.todayIncome,
              );

              final tip = _summaryItem(
                'Tip customer',
                provider.todayTips,
              );

              if (constraints.maxWidth < 260) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    order,
                    const SizedBox(height: 16),
                    tip,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: order),
                  const SizedBox(width: 16),
                  Expanded(child: tip),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, int amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFBBF7D0),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _currency(amount),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // Filter riwayat transaksi.
  Widget _buildFilters() {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Semua transaksi'),
          selected: _filter == _IncomeFilter.all,
          onSelected: (_) {
            setState(() {
              _filter = _IncomeFilter.all;
            });
          },
        ),
        ChoiceChip(
          label: const Text('Hari ini'),
          selected: _filter == _IncomeFilter.today,
          onSelected: (_) {
            setState(() {
              _filter = _IncomeFilter.today;
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<IncomeProvider>(
      builder: (context, provider, child) {
        final transactions = _filter == _IncomeFilter.today
            ? provider.todayTransactions
            : provider.transactions;

        final canEdit = provider.hasLoaded &&
            !provider.isLoading &&
            !provider.isSaving;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Pendapatan'),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: provider.isLoading || provider.isSaving
                    ? null
                    : provider.loadTransactions,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: provider.isLoading && !provider.hasLoaded
                ? const Center(
                    child: AppLoading(
                      message: 'Memuat pendapatan...',
                    ),
                  )
                : provider.error != null && !provider.hasLoaded
                    ? Center(
                        child: AppErrorState(
                          title: 'Gagal memuat pendapatan',
                          description: provider.error,
                          onRetry: provider.loadTransactions,
                        ),
                      )
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 800,
                          ),
                          child: RefreshIndicator(
                            onRefresh: provider.loadTransactions,
                            child: ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                12,
                                20,
                                32,
                              ),
                              children: [
                                Text(
                                  'Setiap perjalanan berarti.',
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Pantau pendapatan dan tip '
                                  'customer dalam satu tempat.',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 24),

                                _buildSummary(provider),
                                const SizedBox(height: 24),

                                AppButton(
                                  label: 'Tambah Pendapatan',
                                  icon: Icons.add_rounded,
                                  isDisabled: !canEdit,
                                  onPressed: () {
                                    _openForm(context, provider);
                                  },
                                ),
                                const SizedBox(height: 28),

                                Text(
                                  'Riwayat pendapatan',
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                _buildFilters(),
                                const SizedBox(height: 16),

                                if (provider.error != null) ...[
                                  Text(
                                    provider.error!,
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                // Daftar transaksi atau empty state.
                                if (transactions.isEmpty)
                                  AppEmptyState(
                                    title: 'Belum ada pendapatan',
                                    description:
                                        'Pendapatan yang kamu catat '
                                        'akan muncul di sini.',
                                    icon: Icons.wallet_outlined,
                                    actionLabel: 'Catat Pendapatan',
                                    onAction: canEdit
                                        ? () {
                                            _openForm(
                                              context,
                                              provider,
                                            );
                                          }
                                        : null,
                                  )
                                else
                                  ...transactions.map((income) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: IncomeTransactionCard(
                                        income: income,
                                        onEdit: canEdit
                                            ? () {
                                                _openForm(
                                                  context,
                                                  provider,
                                                  income: income,
                                                );
                                              }
                                            : null,
                                        onDelete: canEdit
                                            ? () {
                                                _deleteIncome(
                                                  provider,
                                                  income,
                                                );
                                              }
                                            : null,
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ),
                      ),
          ),
        );
      },
    );
  }
}