import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../dto/vehicle_dto.dart';
import '../providers/vehicle_api_provider.dart';

/// Halaman tambah dan edit kendaraan melalui REST API.
class VehicleApiFormPage extends StatefulWidget {
  final VehicleApiProvider provider;
  final VehicleDto? vehicle;

  const VehicleApiFormPage({
    super.key,
    required this.provider,
    this.vehicle,
  });

  @override
  State<VehicleApiFormPage> createState() =>
      _VehicleApiFormPageState();
}

class _VehicleApiFormPageState
    extends State<VehicleApiFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _plateController = TextEditingController();
  final _yearController = TextEditingController();

  bool _isSaving = false;

  String? _submitError;

  final Map<String, String> _serverErrors = {};

  bool get _isEditing => widget.vehicle != null;

  VehicleApiProvider get _provider => widget.provider;

  int get _currentYear => DateTime.now()
      .toUtc()
      .add(const Duration(hours: 7))
      .year;

  @override
  void initState() {
    super.initState();

    final vehicle = widget.vehicle;

    // Mengisi informasi kendaraan pada mode edit.
    if (vehicle != null) {
      _brandController.text = vehicle.brand;
      _modelController.text = vehicle.model;
      _plateController.text = vehicle.plateNumber;
      _yearController.text =
          vehicle.productionYear?.toString() ?? '';
    }
  }

  // Memvalidasi input teks wajib.
  String? _validateRequired(
    String? value, {
    required String label,
    required int maxLength,
  }) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return '$label wajib diisi.';
    }

    if (text.runes.length > maxLength) {
      return '$label maksimal $maxLength karakter.';
    }

    return null;
  }

  // Memvalidasi tahun produksi opsional.
  String? _validateYear(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return null;

    final year = int.tryParse(text);

    if (year == null ||
        year < 1900 ||
        year > _currentYear) {
      return 'Masukkan tahun antara 1900 dan $_currentYear.';
    }

    return null;
  }

  // Membersihkan error server ketika input diperbaiki.
  void _clearFieldError(String field) {
    if (!_serverErrors.containsKey(field)) {
      return;
    }

    setState(() {
      _serverErrors.remove(field);

      if (_serverErrors.isEmpty) {
        _submitError = null;
      }
    });
  }

  // Membuat payload sesuai kontrak API.
  VehicleRequestDto _buildRequest() {
    return VehicleRequestDto(
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      plateNumber: _plateController.text
          .trim()
          .toUpperCase(),
      productionYear: int.tryParse(
        _yearController.text.trim(),
      ),
    );
  }

  // Memuat ulang data ketika status perubahan tidak pasti.
  Future<void> _refreshVehicles() async {
    if (_isSaving || _provider.isBusy) {
      return;
    }

    FocusScope.of(context).unfocus();

    await _provider.refresh();

    if (!mounted) return;

    setState(() {
      _submitError = _provider.error;
      _serverErrors.clear();
    });
  }

  // Menyimpan kendaraan ke backend.
  Future<void> _save() async {
    if (_isSaving || !_provider.canEdit) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _submitError = null;
      _serverErrors.clear();
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final request = _buildRequest();

    setState(() => _isSaving = true);

    final vehicle = widget.vehicle;

    final success = vehicle == null
        ? await _provider.addVehicle(request)
        : await _provider.updateVehicle(
            vehicle.id,
            request,
          );

    if (!mounted) return;

    setState(() {
      _isSaving = false;

      if (!success) {
        _submitError = _provider.error ??
            'Gagal menyimpan kendaraan.';

        _serverErrors.addAll(
          _provider.fieldErrors,
        );
      }
    });

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  // Menampilkan informasi penggunaan kendaraan.
  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      backgroundColor:
          theme.colorScheme.surfaceContainerHighest,
      showBorder: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Jadwal dan riwayat servis dikelola '
              'melalui modul Service Reminder.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan pesan kesalahan penyimpanan.
  Widget _buildError(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      liveRegion: true,
      child: AppCard(
        backgroundColor: theme.colorScheme.errorContainer,
        showBorder: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _submitError ??
                        'Muat ulang daftar kendaraan.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
            if (_provider.requiresRefresh) ...[
              const SizedBox(height: 12),
              AppButton(
                label: 'Muat Ulang Data',
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.outlined,
                isLoading: _provider.isLoading,
                onPressed: _refreshVehicles,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _plateController.dispose();
    _yearController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        final isBusy = _isSaving || _provider.isBusy;

        final vehicleStillExists =
            !_isEditing ||
            _provider.findById(widget.vehicle!.id) != null;

        return PopScope(
          canPop: !isBusy,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                _isEditing
                    ? 'Edit Kendaraan'
                    : 'Tambah Kendaraan',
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
                        // Header halaman kendaraan.
                        Text(
                          'Partner perjalananmu.',
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isEditing
                              ? 'Perbarui informasi kendaraanmu.'
                              : 'Tambahkan motor operasionalmu.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),

                        // Informasi merek kendaraan.
                        AppTextField(
                          label: 'Merek kendaraan',
                          hint: 'Contoh: Honda',
                          controller: _brandController,
                          prefixIcon: Icons.category_outlined,
                          maxLength: 100,
                          enabled: !isBusy,
                          textInputAction: TextInputAction.next,
                          errorText: _serverErrors['brand'],
                          validator: (value) {
                            return _validateRequired(
                              value,
                              label: 'Merek',
                              maxLength: 100,
                            );
                          },
                          onChanged: (_) {
                            _clearFieldError('brand');
                          },
                        ),
                        const SizedBox(height: 16),

                        // Informasi model kendaraan.
                        AppTextField(
                          label: 'Model kendaraan',
                          hint: 'Contoh: Beat',
                          controller: _modelController,
                          prefixIcon: Icons.two_wheeler_rounded,
                          maxLength: 100,
                          enabled: !isBusy,
                          textInputAction: TextInputAction.next,
                          errorText: _serverErrors['model'],
                          validator: (value) {
                            return _validateRequired(
                              value,
                              label: 'Model',
                              maxLength: 100,
                            );
                          },
                          onChanged: (_) {
                            _clearFieldError('model');
                          },
                        ),
                        const SizedBox(height: 16),

                        // Informasi nomor polisi.
                        AppTextField(
                          label: 'Nomor polisi',
                          hint: 'D 1234 ABC',
                          controller: _plateController,
                          prefixIcon: Icons.badge_outlined,
                          maxLength: 20,
                          enabled: !isBusy,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          errorText:
                              _serverErrors['plate_number'],
                          validator: (value) {
                            return _validateRequired(
                              value,
                              label: 'Nomor polisi',
                              maxLength: 20,
                            );
                          },
                          onChanged: (_) {
                            _clearFieldError('plate_number');
                          },
                        ),
                        const SizedBox(height: 16),

                        // Tahun produksi tidak wajib diisi.
                        AppTextField(
                          label: 'Tahun produksi',
                          hint: 'Contoh: 2024',
                          helperText: 'Opsional',
                          controller: _yearController,
                          prefixIcon:
                              Icons.calendar_month_outlined,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          enabled: !isBusy,
                          inputFormatters: [
                            FilteringTextInputFormatter
                                .digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          errorText:
                              _serverErrors['production_year'],
                          validator: _validateYear,
                          onChanged: (_) {
                            _clearFieldError('production_year');
                          },
                        ),
                        const SizedBox(height: 24),

                        _buildInformation(context),
                        const SizedBox(height: 24),

                        // Menampilkan kegagalan dari backend.
                        if (_submitError != null ||
                            _provider.requiresRefresh) ...[
                          _buildError(context),
                          const SizedBox(height: 16),
                        ],

                        if (!vehicleStillExists) ...[
                          Text(
                            'Kendaraan sudah tidak tersedia.',
                            style:
                                theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Tombol penyimpanan kendaraan.
                        AppButton(
                          label: _isEditing
                              ? 'Simpan Perubahan'
                              : 'Simpan Kendaraan',
                          icon: Icons.save_outlined,
                          isLoading: _isSaving,
                          loadingLabel: 'Menyimpan...',
                          isDisabled:
                              !_provider.canEdit ||
                              !vehicleStillExists,
                          onPressed: _save,
                        ),
                        const SizedBox(height: 12),

                        AppButton(
                          label: 'Batal',
                          variant: AppButtonVariant.outlined,
                          isDisabled: isBusy,
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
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