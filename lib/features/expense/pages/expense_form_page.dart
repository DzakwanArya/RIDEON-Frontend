import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../models/expense_model.dart';
import '../providers/expense_provider.dart';

class ExpenseFormPage extends StatefulWidget {
  final ExpenseProvider provider;
  final ExpenseModel? expense;

  final String? initialCategory;
  final int? initialCategoryId;

  const ExpenseFormPage({
    super.key,
    required this.provider,
    this.expense,
    this.initialCategory,
    this.initialCategoryId,
  });

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();

  final _notesController = TextEditingController();

  int? _selectedCategoryId;

  DateTime _selectedDate = ExpenseModel.todayJakarta();

  bool _isSaving = false;

  bool get _isEditing => widget.expense != null;

  // Membatasi input hingga dua digit desimal.
  static final _moneyPattern = RegExp(r'^\d{0,13}(?:[.,]\d{0,2})?$');

  static final _moneyFormatter = TextInputFormatter.withFunction((
    oldValue,
    newValue,
  ) {
    return _moneyPattern.hasMatch(newValue.text) ? newValue : oldValue;
  });

  // Mengubah nominal menjadi satuan perseratus rupiah.
  static int? _parseMinorUnits(String text) {
    final match = RegExp(r'^(\d{1,13})(?:[.,](\d{0,2}))?$').firstMatch(text);

    if (match == null) {
      return null;
    }

    final whole = int.parse(match.group(1)!);

    final fraction = int.parse((match.group(2) ?? '').padRight(2, '0'));

    return whole * 100 + fraction;
  }

  int get _amountMinorUnits => _parseMinorUnits(_amountController.text) ?? 0;

  @override
  void initState() {
    super.initState();

    _initializeForm();
  }

  // Mengisi data awal atau transaksi yang diedit.
  void _initializeForm() {
    final expense = widget.expense;
    final provider = widget.provider;

    final categoryId = expense?.categoryId ?? widget.initialCategoryId;

    if (categoryId != null && provider.findCategory(categoryId) != null) {
      _selectedCategoryId = categoryId;
    } else {
      // Mempertahankan dukungan shortcut kategori lama.
      final categoryName = expense?.category ?? widget.initialCategory;

      if (categoryName != null) {
        for (final category in provider.categories) {
          if (category.name == categoryName) {
            _selectedCategoryId = category.id;
            break;
          }
        }
      }
    }

    if (expense != null) {
      _selectedDate = expense.date;

      _amountController.text = expense.expenseMoney.toJson();

      _notesController.text = expense.notes;
    }
  }

  // Menampilkan nominal dalam format rupiah.
  String _currency(int minorUnits) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: minorUnits % 100 == 0 ? 0 : 2,
    ).format(ExpenseModel.rupiahFromMinorUnits(minorUnits));
  }

  // Memilih tanggal pengeluaran.
  Future<void> _pickDate() async {
    final now = ExpenseModel.todayJakarta();

    final date = await showDatePicker(
      context: context,
      useRootNavigator: false,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: 'Pilih tanggal pengeluaran',
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  // Memvalidasi kategori berdasarkan data backend.
  String? _validateCategory(int? value) {
    if (value == null) {
      return 'Kategori wajib dipilih.';
    }

    if (widget.provider.findCategory(value) == null) {
      return 'Kategori pengeluaran tidak tersedia.';
    }

    return null;
  }

  // Memvalidasi nominal pengeluaran.
  String? _validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nominal pengeluaran wajib diisi.';
    }

    final amount = _parseMinorUnits(value);

    if (amount == null) {
      return 'Format nominal tidak valid.';
    }

    if (amount <= 0) {
      return 'Pengeluaran harus lebih dari Rp0.';
    }

    return null;
  }

  // Memvalidasi panjang catatan.
  String? _validateNotes(String? value) {
    if (value != null && value.trim().length > 1000) {
      return 'Catatan maksimal 1000 karakter.';
    }

    return null;
  }

  // Menampilkan pesan kegagalan.
  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Menyimpan pengeluaran melalui REST API.
  Future<void> _save() async {
    if (_isSaving) return;

    // Memeriksa izin penambahan atau perubahan transaksi.
    final canSave = _isEditing
        ? widget.provider.canEdit
        : widget.provider.canCreate;

    if (!canSave) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.provider.error ?? 'Transaksi belum dapat diproses.',
          ),
        ),
      );

      return;
    }

    final provider = widget.provider;

    if (!provider.canCreate) {
      _showError(provider.error ?? 'Data pengeluaran belum siap.');

      return;
    }

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final categoryId = _selectedCategoryId;

    if (categoryId == null) {
      _showError('Silakan pilih kategori pengeluaran.');

      return;
    }

    final category = provider.findCategory(categoryId);

    if (category == null) {
      _showError('Kategori pengeluaran tidak tersedia.');

      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Membentuk transaksi dengan kategori backend.
    final expense = ExpenseModel.fromMinorUnits(
      id: widget.expense?.id ?? '',
      categoryId: category.id,
      category: category.name,
      categorySlug: category.slug,
      amountMinorUnits: _amountMinorUnits,
      date: _selectedDate,
      notes: _notesController.text.trim(),
    );

    final success = _isEditing
        ? await provider.updateExpense(expense)
        : await provider.addExpense(expense);

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    // Mengarahkan pengguna untuk memeriksa transaksi.
    if (widget.provider.requiresReview) {
      Navigator.of(context).pop(false);
      return;
    }

    _showError(provider.error ?? 'Gagal menyimpan pengeluaran.');
  }

  // Menampilkan pilihan kategori dari API.
  Widget _buildCategoryField() {
    final provider = widget.provider;

    final categories = provider.categories;

    final selectedId =
        categories.any((category) => category.id == _selectedCategoryId)
        ? _selectedCategoryId
        : null;

    return DropdownButtonFormField<int>(
      key: ValueKey(categories.map((item) => item.id).join(',')),
      initialValue: selectedId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Kategori pengeluaran',
        prefixIcon: Icon(Icons.category_outlined),
      ),
      hint: const Text('Pilih kategori'),
      items: categories.map((category) {
        return DropdownMenuItem<int>(
          value: category.id,
          child: Text(category.name, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: _isSaving || categories.isEmpty
          ? null
          : (value) {
              setState(() {
                _selectedCategoryId = value;
              });
            },
      validator: _validateCategory,
    );
  }

  // Menampilkan ringkasan total pengeluaran.
  Widget _buildAmountSummary(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4C1D95), Color(0xFF6D28D9)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total pengeluaran',
            style: TextStyle(color: Color(0xFFDDD6FE)),
          ),
          const SizedBox(height: 10),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _currency(_amountMinorUnits),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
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

    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, child) {
        final provider = widget.provider;

        return PopScope(
          canPop: !_isSaving,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                _isEditing ? 'Edit Pengeluaran' : 'Tambah Pengeluaran',
              ),
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          _isEditing
                              ? 'Perbarui pengeluaranmu.'
                              : 'Catat biaya perjalananmu.',
                          style: theme.textTheme.headlineSmall?.copyWith(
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

                        // Pilihan kategori dari backend.
                        _buildCategoryField(),

                        if (!provider.hasCategories) ...[
                          const SizedBox(height: 8),

                          Text(
                            'Kategori belum tersedia.',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),

                          TextButton.icon(
                            onPressed: provider.isLoading || _isSaving
                                ? null
                                : provider.loadTransactions,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Muat ulang kategori'),
                          ),
                        ],

                        const SizedBox(height: 20),

                        // Input nominal pengeluaran.
                        AppTextField(
                          label: 'Nominal pengeluaran',
                          hint: 'Contoh: 25000',
                          prefixText: 'Rp ',
                          prefixIcon: Icons.wallet_outlined,
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          enabled: !_isSaving,
                          inputFormatters: [_moneyFormatter],
                          validator: _validateAmount,
                          onChanged: (_) {
                            setState(() {});
                          },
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
                              const Icon(Icons.calendar_today_outlined),
                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  DateFormat('dd/MM/yyyy')
                                      .format(_selectedDate),
                                ),
                              ),

                              const Icon(Icons.chevron_right_rounded),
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
                          maxLength: 1000,
                          enabled: !_isSaving,
                          validator: _validateNotes,
                        ),
                        const SizedBox(height: 24),

                        _buildAmountSummary(context),
                        const SizedBox(height: 24),

                        // Tombol menyimpan transaksi.
                        AppButton(
                          label: _isEditing
                              ? 'Simpan Perubahan'
                              : 'Simpan Pengeluaran',
                          variant: AppButtonVariant.secondary,
                          icon: Icons.save_outlined,
                          isLoading: _isSaving,
                          isDisabled: !provider.canCreate,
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
      },
    );
  }
}
