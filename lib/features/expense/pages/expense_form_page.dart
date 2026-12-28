import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../widgets/expense_transaction_card.dart';

class ExpenseFormPage extends StatefulWidget {
  final ExpenseProvider provider;
  final ExpenseModel? expense;
  final String? initialCategory;

  const ExpenseFormPage({
    super.key,
    required this.provider,
    this.expense,
    this.initialCategory,
  });

  @override
  State<ExpenseFormPage> createState() =>
      _ExpenseFormPageState();
}

class _ExpenseFormPageState
    extends State<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedCategory = 'Bensin';
  DateTime _selectedDate = DateTime.now();

  bool _isSaving = false;

  bool get _isEditing => widget.expense != null;

  int get _amount =>
      int.tryParse(_amountController.text) ?? 0;

  @override
  void initState() {
    super.initState();

    // Mengisi data awal atau data yang diedit.
    final expense = widget.expense;

    final category =
        expense?.category ?? widget.initialCategory;

    if (ExpenseModel.categories.contains(category)) {
      _selectedCategory = category!;
    }

    if (expense != null) {
      _selectedDate = expense.date;
      _amountController.text = expense.amount.toString();
      _notesController.text = expense.notes;
    }
  }

  // Memilih tanggal pengeluaran.
  Future<void> _pickDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  // Memvalidasi nominal pengeluaran.
  String? _validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nominal pengeluaran wajib diisi.';
    }

    final amount = int.tryParse(value);

    if (amount == null || amount <= 0) {
      return 'Pengeluaran harus lebih dari Rp0.';
    }

    return null;
  }

  // Menyimpan transaksi.
  Future<void> _save() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final expense = ExpenseModel(
      id: widget.expense?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      category: _selectedCategory,
      amount: _amount,
      date: _selectedDate,
      notes: _notesController.text.trim(),
    );

    final success = _isEditing
        ? await widget.provider.updateExpense(expense)
        : await widget.provider.addExpense(expense);

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.provider.error ??
              'Gagal menyimpan pengeluaran.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isEditing
                ? 'Edit Pengeluaran'
                : 'Tambah Pengeluaran',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 600,
              ),
              child: Form(
                key: _formKey,
                autovalidateMode:
                    AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      _isEditing
                          ? 'Perbarui pengeluaranmu.'
                          : 'Catat biaya perjalananmu.',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kelola biaya operasional agar '
                      'penghasilan bersih lebih terkontrol.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),

                    // Pilihan kategori.
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Kategori pengeluaran',
                        prefixIcon: Icon(
                          Icons.category_outlined,
                        ),
                      ),
                      items: ExpenseModel.categories.map(
                        (category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        },
                      ).toList(),
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value == null) return;

                              setState(() {
                                _selectedCategory = value;
                              });
                            },
                    ),
                    const SizedBox(height: 20),

                    // Nominal pengeluaran.
                    AppTextField(
                      label: 'Nominal pengeluaran',
                      hint: 'Contoh: 25000',
                      prefixText: 'Rp ',
                      prefixIcon: Icons.wallet_outlined,
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      enabled: !_isSaving,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(12),
                      ],
                      validator: _validateAmount,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 20),

                    // Tanggal transaksi.
                    Text(
                      'Tanggal transaksi',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    AppCard(
                      onTap: _isSaving ? null : _pickDate,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              DateFormat('dd/MM/yyyy')
                                  .format(_selectedDate),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Catatan pengeluaran.
                    AppTextField(
                      label: 'Catatan (opsional)',
                      hint: 'Contoh: Isi bensin motor',
                      controller: _notesController,
                      maxLines: 3,
                      maxLength: 200,
                      enabled: !_isSaving,
                    ),
                    const SizedBox(height: 24),

                    // Ringkasan nominal.
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF4C1D95),
                            Color(0xFF6D28D9),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total pengeluaran',
                            style: TextStyle(
                              color: Color(0xFFDDD6FE),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            ExpenseTransactionCard.currency(
                              _amount,
                            ),
                            style: theme.textTheme.headlineMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    AppButton(
                      label: _isEditing
                          ? 'Simpan Perubahan'
                          : 'Simpan Pengeluaran',
                      variant: AppButtonVariant.secondary,
                      icon: Icons.save_outlined,
                      isLoading: _isSaving,
                      loadingLabel: 'Menyimpan...',
                      onPressed: _save,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}