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

import 'income_detail_loader_page.dart';

enum _IncomeFilter { today, all }

class IncomePage extends StatefulWidget {
  const IncomePage({super.key});

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> {
  _IncomeFilter _filter = _IncomeFilter.all;

  // Menampilkan nominal rupiah tanpa membuang pecahan.
  String _currency(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    ).format(amount);
  }

  // Membuka form tambah atau edit.
  Future<void> _openForm(
    BuildContext context,
    IncomeProvider provider, {
    IncomeModel? income,
  }) async {
    if (!provider.canEdit) return;

    final success = await Navigator.of(context, rootNavigator: false)
        .push<bool>(
          MaterialPageRoute(
            builder: (context) =>
                IncomeDetailLoaderPage(provider: provider, income: income),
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

  // Mengonfirmasi penghapusan transaksi.
  Future<void> _deleteIncome(
    IncomeProvider provider,
    IncomeModel income,
  ) async {
    if (!provider.canEdit) return;

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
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
                  color: Theme.of(dialogContext).colorScheme.error,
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

  // Menampilkan ringkasan pendapatan harian.
  Widget _buildSummary(IncomeProvider provider) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14532D), Color(0xFF166534)],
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
                  style: TextStyle(color: Color(0xFFBBF7D0)),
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
            style: const TextStyle(color: Color(0xFFBBF7D0)),
          ),
          const SizedBox(height: 16),

          Divider(color: Colors.white.withValues(alpha: 0.20)),
          const SizedBox(height: 16),

          // Menyesuaikan ringkasan dengan lebar layar.
          LayoutBuilder(
            builder: (context, constraints) {
              final order = _summaryItem(
                'Pendapatan order',
                provider.todayIncome,
              );

              final tip = _summaryItem('Tip customer', provider.todayTips);

              if (constraints.maxWidth < 260) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [order, const SizedBox(height: 16), tip],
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

  // Menampilkan rincian nominal.
  Widget _summaryItem(String label, num amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFFBBF7D0), fontSize: 12),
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

  // Menampilkan pilihan filter transaksi.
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

  // Menampilkan daftar transaksi.
  Widget _buildContent(BuildContext context, IncomeProvider provider) {
    final theme = Theme.of(context);

    final transactions = _filter == _IncomeFilter.today
        ? provider.todayTransactions
        : provider.transactions;

    final canEdit = provider.canEdit;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: RefreshIndicator(
          onRefresh: provider.loadTransactions,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                'Setiap perjalanan berarti.',
                style: theme.textTheme.titleLarge?.copyWith(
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

              // Tombol tambah pendapatan.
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
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),

              _buildFilters(),
              const SizedBox(height: 16),

              // Menampilkan pesan error API.
              if (provider.requiresReview) ...[
                if (provider.requiresRefresh)
                  AppButton(
                    label: 'Muat Ulang Transaksi',
                    icon: Icons.refresh_rounded,
                    isLoading: provider.isLoading,
                    isDisabled: provider.isLoading,
                    onPressed: () {
                      provider.loadTransactions();
                    },
                  )
                else ...[
                  if (_filter != _IncomeFilter.all)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Pilih Semua transaksi untuk memeriksa riwayat.',
                      ),
                    ),
                  AppButton(
                    label: 'Saya Sudah Memeriksa Transaksi',
                    icon: Icons.fact_check_outlined,
                    isDisabled: _filter != _IncomeFilter.all,
                    onPressed: () {
                      if (_filter == _IncomeFilter.all) {
                        provider.confirmTransactionReview();
                      }
                    },
                  ),
                ],
                const SizedBox(height: 16),
              ],

              if (provider.error != null) ...[
                Text(
                  provider.error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],

              // Menampilkan empty state.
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
                          _openForm(context, provider);
                        }
                      : null,
                )
              else
                // Menampilkan transaksi dari backend.
                ...transactions.map((income) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IncomeTransactionCard(
                      income: income,
                      onEdit: canEdit
                          ? () {
                              _openForm(context, provider, income: income);
                            }
                          : null,
                      onDelete: canEdit
                          ? () {
                              _deleteIncome(provider, income);
                            }
                          : null,
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  // Mengelola loading, error, dan data.
  Widget _buildBody(BuildContext context, IncomeProvider provider) {
    if (provider.isLoading && !provider.hasLoaded) {
      return const Center(child: AppLoading(message: 'Memuat pendapatan...'));
    }

    if (provider.error != null && !provider.hasLoaded) {
      return Center(
        child: AppErrorState(
          title: 'Gagal memuat pendapatan',
          description: provider.error,
          onRetry: provider.loadTransactions,
        ),
      );
    }

    return _buildContent(context, provider);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<IncomeProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Pendapatan'),
            automaticallyImplyLeading: false,
            actions: [
              // Memuat ulang data pendapatan.
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: provider.isLoading || provider.isSaving
                    ? null
                    : provider.loadTransactions,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: SafeArea(child: _buildBody(context, provider)),
        );
      },
    );
  }
}
