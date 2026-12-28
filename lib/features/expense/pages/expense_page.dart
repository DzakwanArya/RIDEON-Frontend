import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../widgets/expense_transaction_card.dart';
import 'expense_form_page.dart';

class ExpensePage extends StatefulWidget {
  const ExpensePage({super.key});

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage> {
  bool _todayOnly = false;
  String? _selectedCategory;

  String _currency(int amount) {
    return ExpenseTransactionCard.currency(amount);
  }

  // Membuka form tambah atau edit.
  Future<void> _openForm(
    ExpenseProvider provider, {
    ExpenseModel? expense,
    String? category,
  }) async {
    final success = await Navigator.of(
      context,
      rootNavigator: true,
    ).push<bool>(
      MaterialPageRoute(
        builder: (context) => ExpenseFormPage(
          provider: provider,
          expense: expense,
          initialCategory: category,
        ),
      ),
    );

    if (!mounted || success != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          expense == null
              ? 'Pengeluaran berhasil ditambahkan.'
              : 'Pengeluaran berhasil diperbarui.',
        ),
      ),
    );
  }

  // Konfirmasi penghapusan transaksi.
  Future<void> _deleteExpense(
    ExpenseProvider provider,
    ExpenseModel expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus pengeluaran?'),
          content: Text(
            'Pengeluaran ${expense.category} sebesar '
            '${_currency(expense.amount)} akan dihapus.',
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

    final success = await provider.deleteExpense(
      expense.id,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Pengeluaran berhasil dihapus.'
              : provider.error ??
                  'Gagal menghapus pengeluaran.',
        ),
      ),
    );
  }

  // Ringkasan pengeluaran harian.
  Widget _buildSummary(ExpenseProvider provider) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4C1D95),
            Color(0xFF6D28D9),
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
                  'Pengeluaran hari ini',
                  style: TextStyle(
                    color: Color(0xFFDDD6FE),
                  ),
                ),
              ),
              Icon(
                Icons.trending_down_rounded,
                color: Color(0xFFDDD6FE),
                size: 30,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _currency(provider.todayExpense),
            style: theme.textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${provider.todayTransactions.length} transaksi',
            style: const TextStyle(
              color: Color(0xFFDDD6FE),
            ),
          ),
          const SizedBox(height: 16),
          Divider(
            color: Colors.white.withValues(alpha: 0.20),
          ),
          const SizedBox(height: 12),
          const Text(
            'Total seluruh pengeluaran',
            style: TextStyle(
              color: Color(0xFFDDD6FE),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currency(provider.totalExpense),
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // Akses cepat berdasarkan kategori.
  Widget _buildCategories(
    ExpenseProvider provider,
    bool canEdit,
  ) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 320 ? 4 : 2;
        const spacing = 12.0;

        final width =
            (constraints.maxWidth - spacing * (columns - 1)) /
                columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: ExpenseModel.categories.map((category) {
            return SizedBox(
              width: width,
              child: Material(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: canEdit
                      ? () {
                          _openForm(
                            provider,
                            category: category,
                          );
                        }
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: ExpenseTransactionCard
                                .categoryColor(category),
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                          child: Icon(
                            ExpenseTransactionCard
                                .categoryIcon(category),
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          category,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // Filter tanggal dan kategori.
  Widget _buildFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Semua transaksi'),
              selected: !_todayOnly,
              onSelected: (_) {
                setState(() {
                  _todayOnly = false;
                });
              },
            ),
            ChoiceChip(
              label: const Text('Hari ini'),
              selected: _todayOnly,
              onSelected: (_) {
                setState(() {
                  _todayOnly = true;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _selectedCategory ?? 'Semua',
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Filter kategori',
            prefixIcon: Icon(Icons.filter_list_rounded),
          ),
          items: [
            'Semua',
            ...ExpenseModel.categories,
          ].map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategory =
                  value == 'Semua' ? null : value;
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final source = _todayOnly
            ? provider.todayTransactions
            : provider.transactions;

        final transactions = source.where((item) {
          return _selectedCategory == null ||
              item.category == _selectedCategory;
        }).toList();

        final canEdit = provider.hasLoaded &&
            !provider.isLoading &&
            !provider.isSaving;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Pengeluaran'),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed:
                    provider.isLoading || provider.isSaving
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
                      message: 'Memuat pengeluaran...',
                    ),
                  )
                : provider.error != null &&
                        !provider.hasLoaded
                    ? Center(
                        child: AppErrorState(
                          title: 'Gagal memuat pengeluaran',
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
                                  'Kendalikan pengeluaranmu.',
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Catat setiap biaya operasional '
                                  'untuk menjaga penghasilan bersih.',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 24),

                                _buildSummary(provider),
                                const SizedBox(height: 24),

                                AppButton(
                                  label: 'Tambah Pengeluaran',
                                  icon: Icons.add_rounded,
                                  variant:
                                      AppButtonVariant.secondary,
                                  isDisabled: !canEdit,
                                  onPressed: () {
                                    _openForm(provider);
                                  },
                                ),
                                const SizedBox(height: 28),

                                Text(
                                  'Kategori pengeluaran',
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                _buildCategories(
                                  provider,
                                  canEdit,
                                ),
                                const SizedBox(height: 28),

                                Text(
                                  'Riwayat pengeluaran',
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                _buildFilters(),
                                const SizedBox(height: 20),

                                if (provider.error != null) ...[
                                  Text(
                                    provider.error!,
                                    style: TextStyle(
                                      color:
                                          theme.colorScheme.error,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                // Riwayat transaksi pengeluaran.
                                if (transactions.isEmpty)
                                  AppEmptyState(
                                    title: 'Belum ada pengeluaran',
                                    description:
                                        'Tidak ada transaksi yang '
                                        'sesuai dengan filter saat ini.',
                                    icon: Icons.receipt_long_outlined,
                                    actionLabel:
                                        'Catat Pengeluaran',
                                    onAction: canEdit
                                        ? () {
                                            _openForm(provider);
                                          }
                                        : null,
                                  )
                                else
                                  ...transactions.map((expense) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: ExpenseTransactionCard(
                                        expense: expense,
                                        onEdit: canEdit
                                            ? () {
                                                _openForm(
                                                  provider,
                                                  expense: expense,
                                                );
                                              }
                                            : null,
                                        onDelete: canEdit
                                            ? () {
                                                _deleteExpense(
                                                  provider,
                                                  expense,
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