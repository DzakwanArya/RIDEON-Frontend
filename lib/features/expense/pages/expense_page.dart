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

  int? _selectedCategoryId;

  // Menampilkan nominal rupiah.
  String _currency(num amount) {
    return ExpenseTransactionCard.currency(amount);
  }

  // Membuka form tambah atau edit.
  Future<void> _openForm(
    ExpenseProvider provider, {
    ExpenseModel? expense,
    int? categoryId,
  }) async {
    if (!provider.canCreate) return;

    final success = await Navigator.of(context, rootNavigator: false)
        .push<bool>(
          MaterialPageRoute(
            builder: (context) => ExpenseFormPage(
              provider: provider,
              expense: expense,
              initialCategoryId: categoryId,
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

  // Mengonfirmasi penghapusan transaksi.
  Future<void> _deleteExpense(
    ExpenseProvider provider,
    ExpenseModel expense,
  ) async {
    if (!provider.canEdit) return;

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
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
                  color: Theme.of(dialogContext).colorScheme.error,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final success = await provider.deleteExpense(expense.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Pengeluaran berhasil dihapus.'
              : provider.error ?? 'Gagal menghapus pengeluaran.',
        ),
      ),
    );
  }

  // Menampilkan ringkasan pengeluaran.
  Widget _buildSummary(ExpenseProvider provider) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4C1D95), Color(0xFF6D28D9)],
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
                  style: TextStyle(color: Color(0xFFDDD6FE)),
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

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _currency(provider.todayExpense),
              style: theme.textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),

          Text(
            '${provider.todayTransactions.length} transaksi',
            style: const TextStyle(color: Color(0xFFDDD6FE)),
          ),
          const SizedBox(height: 16),

          Divider(color: Colors.white.withValues(alpha: 0.20)),
          const SizedBox(height: 12),

          const Text(
            'Total seluruh pengeluaran',
            style: TextStyle(color: Color(0xFFDDD6FE)),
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

  // Menampilkan akses cepat kategori dari backend.
  Widget _buildCategories(ExpenseProvider provider) {
    final theme = Theme.of(context);

    final categories = provider.categories;

    if (categories.isEmpty) {
      return AppEmptyState(
        title: 'Kategori belum tersedia',
        description: 'Muat ulang untuk mengambil kategori.',
        icon: Icons.category_outlined,
        actionLabel: 'Muat ulang',
        onAction: provider.isLoading || provider.isSaving
            ? null
            : provider.loadTransactions,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 320 ? 4 : 2;

        const spacing = 12.0;

        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: categories.map((category) {
            final color = ExpenseTransactionCard.categoryColor(
              category.name,
              slug: category.slug,
            );

            final icon = ExpenseTransactionCard.categoryIcon(
              category.name,
              slug: category.slug,
            );

            return SizedBox(
              width: width,
              child: Material(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: provider.canCreate
                      ? () {
                          _openForm(provider, categoryId: category.id);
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
                            color: color,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(icon, color: const Color(0xFF111827)),
                        ),
                        const SizedBox(height: 10),

                        Text(
                          category.name,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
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

  // Memeriksa kategori filter yang tersedia.
  int? _activeCategoryId(ExpenseProvider provider) {
    final id = _selectedCategoryId;

    if (id == null || provider.findCategory(id) == null) {
      return null;
    }

    return id;
  }

  // Menampilkan filter tanggal dan kategori.
  Widget _buildFilters(ExpenseProvider provider) {
    final categories = provider.categories;

    final activeCategoryId = _activeCategoryId(provider);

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

        // Menggunakan ID kategori untuk filter.
        DropdownButtonFormField<int>(
          key: ValueKey(categories.map((category) => category.id).join(',')),
          initialValue: activeCategoryId ?? 0,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Filter kategori',
            prefixIcon: Icon(Icons.filter_list_rounded),
          ),
          items: [
            const DropdownMenuItem<int>(
              value: 0,
              child: Text('Semua kategori'),
            ),

            ...categories.map((category) {
              return DropdownMenuItem<int>(
                value: category.id,
                child: Text(category.name, overflow: TextOverflow.ellipsis),
              );
            }),
          ],

          onChanged: (value) {
            setState(() {
              _selectedCategoryId = value == 0 ? null : value;
            });
          },
        ),
      ],
    );
  }

  // Mengambil transaksi sesuai filter aktif.
  List<ExpenseModel> _filteredTransactions(ExpenseProvider provider) {
    final source = _todayOnly
        ? provider.todayTransactions
        : provider.transactions;

    final categoryId = _activeCategoryId(provider);

    return source.where((item) {
      return categoryId == null || item.categoryId == categoryId;
    }).toList();
  }

  // Menampilkan konten halaman pengeluaran.
  Widget _buildContent(BuildContext context, ExpenseProvider provider) {
    final theme = Theme.of(context);

    final transactions = _filteredTransactions(provider);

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
                'Kendalikan pengeluaranmu.',
                style: theme.textTheme.titleLarge?.copyWith(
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

              // Ringkasan pengeluaran.
              _buildSummary(provider),
              const SizedBox(height: 24),

              // Tombol tambah transaksi.
              AppButton(
                label: 'Tambah Pengeluaran',
                icon: Icons.add_rounded,
                variant: AppButtonVariant.secondary,
                isDisabled: !provider.canCreate,
                onPressed: () {
                  _openForm(provider);
                },
              ),
              const SizedBox(height: 28),

              Text(
                'Kategori pengeluaran',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),

              // Daftar kategori dinamis.
              _buildCategories(provider),
              const SizedBox(height: 28),

              Text(
                'Riwayat pengeluaran',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),

              // Filter transaksi.
              _buildFilters(provider),
              const SizedBox(height: 20),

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
                else
                  AppButton(
                    label: 'Periksa Semua Transaksi',
                    icon: Icons.fact_check_outlined,
                    isDisabled: provider.isLoading,
                    onPressed: () async {
                      final records = provider.transactions;

                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: const Text('Periksa Riwayat Pengeluaran'),
                            content: SizedBox(
                              width: 420,
                              height: 300,
                              child: Column(
                                children: [
                                  const Text(
                                    'Pastikan apakah transaksi sebelumnya '
                                    'sudah tercatat sebelum menyimpan ulang.',
                                  ),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: records.isEmpty
                                        ? const Center(
                                            child: Text(
                                              'Belum ada transaksi pengeluaran.',
                                            ),
                                          )
                                        : ListView.builder(
                                            itemCount: records.length,
                                            itemBuilder: (context, index) {
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 8,
                                                ),
                                                child: ExpenseTransactionCard(
                                                  expense: records[index],
                                                  onEdit: null,
                                                  onDelete: null,
                                                ),
                                              );
                                            },
                                          ),
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(dialogContext).pop(false);
                                },
                                child: const Text('Batal'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  Navigator.of(dialogContext).pop(true);
                                },
                                child: const Text('Sudah Diperiksa'),
                              ),
                            ],
                          );
                        },
                      );

                      if (!mounted || confirmed != true) return;

                      provider.confirmTransactionReview();
                    },
                  ),
                const SizedBox(height: 16),
              ],

              if (provider.error != null) ...[
                Text(
                  provider.error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],

              // Menampilkan kondisi tanpa transaksi.
              if (transactions.isEmpty)
                AppEmptyState(
                  title: 'Belum ada pengeluaran',
                  description:
                      'Tidak ada transaksi yang '
                      'sesuai dengan filter saat ini.',
                  icon: Icons.receipt_long_outlined,
                  actionLabel: 'Catat Pengeluaran',
                  onAction: provider.canCreate
                      ? () {
                          _openForm(provider);
                        }
                      : null,
                )
              else
                // Menampilkan transaksi dari backend.
                ...transactions.map((expense) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ExpenseTransactionCard(
                      expense: expense,
                      onEdit: provider.canCreate
                          ? () {
                              _openForm(provider, expense: expense);
                            }
                          : null,
                      onDelete: provider.canEdit
                          ? () {
                              _deleteExpense(provider, expense);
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
  Widget _buildBody(BuildContext context, ExpenseProvider provider) {
    if (provider.isLoading && !provider.hasLoaded) {
      return const Center(child: AppLoading(message: 'Memuat pengeluaran...'));
    }

    if (provider.error != null && !provider.hasLoaded) {
      return Center(
        child: AppErrorState(
          title: 'Gagal memuat pengeluaran',
          description: provider.error,
          onRetry: provider.loadTransactions,
        ),
      );
    }

    return _buildContent(context, provider);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Pengeluaran'),
            automaticallyImplyLeading: false,
            actions: [
              // Memperbarui data dari backend.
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
