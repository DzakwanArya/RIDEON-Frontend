import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../models/vehicle_model.dart';
import '../providers/vehicle_provider.dart';

class VehicleFormPage extends StatefulWidget {
  final VehicleProvider provider;
  final VehicleModel? vehicle;

  const VehicleFormPage({
    super.key,
    required this.provider,
    this.vehicle,
  });

  @override
  State<VehicleFormPage> createState() =>
      _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _plateController = TextEditingController();
  final _yearController = TextEditingController();

  DateTime _lastServiceDate = DateTime.now();

  int _interval = 3;
  bool _isPrimary = false;
  bool _isSaving = false;

  bool get _isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();

    final vehicle = widget.vehicle;

    _yearController.text = DateTime.now().year.toString();
    _isPrimary = widget.provider.vehicles.isEmpty;

    // Mengisi form pada mode edit.
    if (vehicle != null) {
      _nameController.text = vehicle.name;
      _brandController.text = vehicle.brand;
      _plateController.text = vehicle.plateNumber;
      _yearController.text = vehicle.year.toString();

      _lastServiceDate = vehicle.lastServiceDate;
      _interval = vehicle.serviceIntervalMonths;
      _isPrimary = vehicle.isPrimary;
    }
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi.';
    }

    return null;
  }

  String? _validateYear(String? value) {
    final year = int.tryParse(value ?? '');

    if (year == null ||
        year < 1900 ||
        year > DateTime.now().year) {
      return 'Tahun kendaraan tidak valid.';
    }

    return null;
  }

  // Memilih tanggal service terakhir.
  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _lastServiceDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (date != null && mounted) {
      setState(() => _lastServiceDate = date);
    }
  }

  // Menyimpan informasi kendaraan.
  Future<void> _save() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);

    final serviceDate = DateUtils.dateOnly(_lastServiceDate);

    final history = [
      ...?widget.vehicle?.serviceHistory,
    ];

    if (!history.any(
      (item) => DateUtils.isSameDay(item, serviceDate),
    )) {
      history.add(serviceDate);
    }

    history.sort((a, b) => b.compareTo(a));

    final vehicle = VehicleModel(
      id: widget.vehicle?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      brand: _brandController.text.trim(),
      plateNumber: _plateController.text
          .trim()
          .toUpperCase()
          .replaceAll(RegExp(r'\s+'), ' '),
      year: int.parse(_yearController.text),
      isPrimary: _isPrimary,
      lastServiceDate: serviceDate,
      serviceIntervalMonths: _interval,
      serviceHistory: List.unmodifiable(history),
    );

    final success = _isEditing
        ? await widget.provider.updateVehicle(vehicle)
        : await widget.provider.addVehicle(vehicle);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (success) {
      Navigator.of(context).pop(true);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.provider.error ??
              'Data kendaraan tidak valid atau sudah ada.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _plateController.dispose();
    _yearController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final preview = VehicleModel(
      id: 'preview',
      name: '',
      brand: '',
      plateNumber: '',
      year: DateTime.now().year,
      lastServiceDate: _lastServiceDate,
      serviceIntervalMonths: _interval,
    );

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isEditing ? 'Edit Kendaraan' : 'Tambah Kendaraan',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Partner perjalananmu.',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Lengkapi informasi motor operasionalmu.',
                    ),
                    const SizedBox(height: 24),

                    // Informasi kendaraan.
                    AppTextField(
                      label: 'Nama kendaraan',
                      hint: 'Honda Beat',
                      controller: _nameController,
                      prefixIcon: Icons.two_wheeler_rounded,
                      validator: _required,
                      enabled: !_isSaving,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Merek',
                      hint: 'Honda',
                      controller: _brandController,
                      prefixIcon: Icons.category_outlined,
                      validator: _required,
                      enabled: !_isSaving,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Nomor polisi',
                      hint: 'D 1234 ABC',
                      controller: _plateController,
                      prefixIcon: Icons.badge_outlined,
                      validator: _required,
                      maxLength: 15,
                      enabled: !_isSaving,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Tahun kendaraan',
                      hint: '2024',
                      controller: _yearController,
                      prefixIcon: Icons.calendar_month_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      validator: _validateYear,
                      enabled: !_isSaving,
                    ),
                    const SizedBox(height: 24),

                    // Pengaturan jadwal service.
                    Text(
                      'Jadwal perawatan',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      onTap: _isSaving ? null : _pickDate,
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text('Service terakhir'),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd/MM/yyyy')
                                      .format(_lastServiceDate),
                                  style: theme.textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _interval,
                      decoration: const InputDecoration(
                        labelText: 'Interval service',
                        prefixIcon: Icon(Icons.build_outlined),
                      ),
                      items: List.generate(12, (index) {
                        final month = index + 1;

                        return DropdownMenuItem(
                          value: month,
                          child: Text('$month bulan'),
                        );
                      }),
                      onChanged: _isSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _interval = value);
                              }
                            },
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Kendaraan utama'),
                        subtitle: const Text(
                          'Tampilkan pada Dashboard',
                        ),
                        value: _isPrimary,
                        onChanged: _isSaving ||
                                widget.provider.vehicles.isEmpty
                            ? null
                            : (value) {
                                setState(() => _isPrimary = value);
                              },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Preview jadwal service.
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF14532D),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Service berikutnya',
                            style: TextStyle(
                              color: Color(0xFFBBF7D0),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            DateFormat('dd/MM/yyyy')
                                .format(preview.nextServiceDate),
                            style: theme.textTheme.headlineMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            preview.countdownLabel,
                            style: const TextStyle(
                              color: Color(0xFFBBF7D0),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: _isEditing
                          ? 'Simpan Perubahan'
                          : 'Simpan Kendaraan',
                      icon: Icons.save_outlined,
                      isLoading: _isSaving,
                      loadingLabel: 'Menyimpan...',
                      onPressed: _save,
                    ),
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