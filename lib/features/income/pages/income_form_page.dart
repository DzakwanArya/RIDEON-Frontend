import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../models/income_model.dart';
import '../providers/income_provider.dart';

class IncomeFormPage extends StatefulWidget {
  final IncomeProvider provider;
  final IncomeModel? income;

  const IncomeFormPage({super.key, required this.provider, this.income});

  @override
  State<IncomeFormPage> createState() => _IncomeFormPageState();
}

class _IncomeFormPageState extends State<IncomeFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _tipController = TextEditingController();
  final _notesController = TextEditingController();

  // Menggunakan platform sesuai kontrak backend.
  static const _platforms = IncomeModel.platforms;

  String _selectedPlatform = 'Gojek';

  DateTime _selectedDate = IncomeModel.todayJakarta();

  bool _isSaving = false;

  bool get _isEditing => widget.income != null;

  // Membatasi input nominal hingga dua digit desimal.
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

  int get _amount => _parseMinorUnits(_amountController.text) ?? 0;

  int get _tip => _parseMinorUnits(_tipController.text) ?? 0;

  int get _total => _amount + _tip;

  @override
  void initState() {
    super.initState();

    // Mengisi data pada mode edit.
    final income = widget.income;

    if (income != null) {
      _selectedPlatform = _platforms.contains(income.platform)
          ? income.platform
          : 'Lainnya';

      _selectedDate = income.date;

      _amountController.text = income.orderMoney.toJson();

      _tipController.text = income.tipMoney.toJson();

      _notesController.text = income.notes;
    }
  }

  // Mengubah nominal menjadi format rupiah.
  String _currency(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: amount % 100 == 0 ? 0 : 2,
    ).format(IncomeModel.rupiahFromMinorUnits(amount));
  }

  // Memilih tanggal transaksi.
  Future<void> _pickDate() async {
    final now = IncomeModel.todayJakarta();

    final date = await showDatePicker(
      context: context,
      useRootNavigator: false,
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

  // Memvalidasi pendapatan order.
  String? _validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Pendapatan wajib diisi.';
    }

    final amount = _parseMinorUnits(value);

    if (amount == null || amount <= 0) {
      return 'Pendapatan harus lebih dari Rp0.';
    }

    return null;
  }

  // Memvalidasi nominal tip customer.
  String? _validateTip(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    final tip = _parseMinorUnits(value);

    if (tip == null || tip < 0) {
      return 'Nominal tip tidak valid.';
    }

    return null;
  }

  // Mengirim transaksi ke backend.
  Future<void> _save() async {
    if (_isSaving) return;

    if (!widget.provider.canEdit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.provider.error ?? 'Transaksi belum dapat diproses.',
          ),
        ),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final income = IncomeModel.fromMinorUnits(
      id: widget.income?.id ?? '',
      platform: _selectedPlatform,
      amountMinorUnits: _amount,
      tipMinorUnits: _tip,
      totalMinorUnits: _total,
      date: _selectedDate,
      notes: _notesController.text.trim(),
    );

    final success = _isEditing
        ? await widget.provider.updateIncome(income)
        : await widget.provider.addIncome(income);

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    // Memeriksa transaksi dengan hasil tidak pasti.
    if (widget.provider.requiresReview) {
      Navigator.of(context).pop(false);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.provider.error ?? 'Gagal menyimpan transaksi.'),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _tipController.dispose();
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
          title: Text(_isEditing ? 'Edit Pendapatan' : 'Tambah Pendapatan'),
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
                          ? 'Perbarui pendapatanmu.'
                          : 'Catat hasil perjalananmu.',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      'Pisahkan penghasilan order dan tip '
                      'agar laporan lebih akurat.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),

                    // Pilihan platform.
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPlatform,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Platform',
                        prefixIcon: Icon(Icons.two_wheeler_rounded),
                      ),
                      items: _platforms.map((platform) {
                        return DropdownMenuItem(
                          value: platform,
                          child: Text(platform),
                        );
                      }).toList(),
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value == null) return;

                              setState(() {
                                _selectedPlatform = value;
                              });
                            },
                    ),
                    const SizedBox(height: 20),

                    // Input pendapatan order.
                    AppTextField(
                      label: 'Pendapatan order',
                      hint: 'Contoh: 50000',
                      prefixText: 'Rp ',
                      controller: _amountController,
                      prefixIcon: Icons.wallet_outlined,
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

                    // Input tip customer.
                    AppTextField(
                      label: 'Tip customer',
                      hint: 'Contoh: 5000',
                      prefixText: 'Rp ',
                      helperText: 'Kosongkan jika tidak ada tip.',
                      controller: _tipController,
                      prefixIcon: Icons.volunteer_activism_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      enabled: !_isSaving,
                      inputFormatters: [_moneyFormatter],
                      validator: _validateTip,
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
                              DateFormat('dd/MM/yyyy').format(_selectedDate),
                            ),
                          ),

                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Catatan transaksi.
                    AppTextField(
                      label: 'Catatan (opsional)',
                      hint: 'Tambahkan catatan pendapatan',
                      controller: _notesController,
                      maxLines: 3,
                      maxLength: 1000,
                      enabled: !_isSaving,
                    ),
                    const SizedBox(height: 24),

                    // Ringkasan total pemasukan.
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF14532D), Color(0xFF166534)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total pemasukan',
                            style: TextStyle(color: Color(0xFFBBF7D0)),
                          ),
                          const SizedBox(height: 10),

                          Text(
                            _currency(_total),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Tombol menyimpan transaksi.
                    AppButton(
                      label: _isEditing
                          ? 'Simpan Perubahan'
                          : 'Simpan Pendapatan',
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
