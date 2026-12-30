import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../../vehicle/providers/vehicle_api_provider.dart';

import '../dto/service_reminder_dto.dart';
import '../providers/service_reminder_provider.dart';

/// Halaman tambah dan edit jadwal servis.
class ServiceReminderFormPage extends StatefulWidget {
  final ServiceReminderProvider provider;
  final VehicleApiProvider vehicleProvider;
  final ServiceReminderDto? reminder;
  final int? initialVehicleId;

  const ServiceReminderFormPage({
    super.key,
    required this.provider,
    required this.vehicleProvider,
    this.reminder,
    this.initialVehicleId,
  });

  @override
  State<ServiceReminderFormPage> createState() =>
      _ServiceReminderFormPageState();
}

class _ServiceReminderFormPageState
    extends State<ServiceReminderFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _serviceTypeController = TextEditingController();
  final _intervalController = TextEditingController(
    text: '3',
  );
  final _notesController = TextEditingController();

  int? _selectedVehicleId;

  DateTime? _lastServiceDate;

  bool _isSaving = false;

  String? _submitError;

  final Map<String, String> _serverErrors = {};

  bool get _isEditing =>
      widget.reminder != null;

  ServiceReminderProvider get _provider =>
      widget.provider;

  VehicleApiProvider get _vehicleProvider =>
      widget.vehicleProvider;

  // Mengambil tanggal hari ini berdasarkan WIB.
  DateTime get _todayJakarta {
    final now = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 7));

    return DateTime(
      now.year,
      now.month,
      now.day,
    );
  }

  @override
  void initState() {
    super.initState();

    final reminder = widget.reminder;

    // Mengisi form pada mode edit.
    if (reminder != null) {
      _selectedVehicleId = reminder.vehicleId;

      _serviceTypeController.text =
          reminder.serviceType;

      _intervalController.text =
          reminder.intervalMonths.toString();

      _notesController.text =
          reminder.notes ?? '';

      _lastServiceDate =
          reminder.lastServiceDate;

      return;
    }

    // Memilih kendaraan jika dibuka dari halaman kendaraan.
    final initialId = widget.initialVehicleId;

    if (initialId != null &&
        _vehicleProvider.findById(initialId) != null) {
      _selectedVehicleId = initialId;
    } else if (_vehicleProvider.totalVehicles == 1) {
      _selectedVehicleId =
          _vehicleProvider.vehicles.first.id;
    }
  }

  // Mengubah tanggal menjadi format yang mudah dibaca.
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Memvalidasi kendaraan yang dipilih.
  String? _validateVehicle(int? value) {
    if (value == null) {
      return 'Pilih kendaraan terlebih dahulu.';
    }

    if (_vehicleProvider.findById(value) == null) {
      return 'Kendaraan tidak tersedia.';
    }

    return null;
  }

  // Memvalidasi jenis servis.
  String? _validateServiceType(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Jenis servis wajib diisi.';
    }

    if (text.runes.length > 100) {
      return 'Jenis servis maksimal 100 karakter.';
    }

    return null;
  }

  // Memvalidasi tanggal servis terakhir.
  String? _validateServiceDate(DateTime? value) {
    if (value == null) {
      return 'Pilih tanggal servis terakhir.';
    }

    final selectedDate = DateUtils.dateOnly(value);

    if (selectedDate.isAfter(_todayJakarta)) {
      return 'Tanggal servis tidak boleh melebihi hari ini.';
    }

    return null;
  }

  // Memvalidasi interval servis.
  String? _validateInterval(String? value) {
    final interval = int.tryParse(
      value?.trim() ?? '',
    );

    if (interval == null) {
      return 'Masukkan interval servis.';
    }

    if (interval < 1 || interval > 60) {
      return 'Interval harus antara 1–60 bulan.';
    }

    return null;
  }

  // Memvalidasi catatan servis.
  String? _validateNotes(String? value) {
    final text = value?.trim() ?? '';

    if (text.runes.length > 1000) {
      return 'Catatan maksimal 1.000 karakter.';
    }

    return null;
  }

  // Membersihkan pesan validasi dari backend.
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

  // Memilih tanggal servis terakhir.
  Future<void> _pickServiceDate(
    FormFieldState<DateTime> field,
  ) async {
    if (_isSaving ||
        _provider.isBusy ||
        _vehicleProvider.isBusy) {
      return;
    }

    FocusScope.of(context).unfocus();

    final today = _todayJakarta;

    var initialDate =
        _lastServiceDate ?? today;

    if (initialDate.isAfter(today)) {
      initialDate = today;
    }

    final minimumDate =
        initialDate.isBefore(DateTime(1900))
            ? initialDate
            : DateTime(1900);

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: minimumDate,
      lastDate: today,
      helpText: 'Pilih tanggal servis terakhir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (!mounted ||
        !field.mounted ||
        selectedDate == null) {
      return;
    }

    field.didChange(selectedDate);

    setState(() {
      _lastServiceDate = selectedDate;
      _serverErrors.remove('last_service_date');

      if (_serverErrors.isEmpty) {
        _submitError = null;
      }
    });
  }

  // Membuat request sesuai kontrak backend.
  ServiceReminderRequestDto _buildRequest() {
    final notes =
        _notesController.text.trim();

    return ServiceReminderRequestDto(
      vehicleId: _selectedVehicleId!,
      serviceType:
          _serviceTypeController.text.trim(),
      lastServiceDate: _lastServiceDate!,
      intervalMonths: int.parse(
        _intervalController.text.trim(),
      ),
      notes: notes.isEmpty ? null : notes,
    );
  }

  // Menyimpan jadwal servis ke REST API.
  Future<void> _save() async {
    if (_isSaving ||
        !_provider.canEdit ||
        _vehicleProvider.isBusy ||
        !_vehicleProvider.hasLoaded ||
        _vehicleProvider.requiresRefresh) {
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

    if (_selectedVehicleId == null ||
        _lastServiceDate == null) {
      return;
    }

    final request = _buildRequest();

    setState(() {
      _isSaving = true;
    });

    final reminder = widget.reminder;

    final success = reminder == null
        ? await _provider.addReminder(request)
        : await _provider.updateReminder(
            reminder.id,
            request,
          );

    if (!mounted) return;

    setState(() {
      _isSaving = false;

      if (!success) {
        _submitError =
            _provider.error ??
            'Gagal menyimpan jadwal servis.';

        _serverErrors.addAll(
          _provider.fieldErrors,
        );
      }
    });

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  // Menampilkan dropdown kendaraan dari backend.
  Widget _buildVehicleDropdown(
    bool isBusy,
  ) {
    final vehicles =
        _vehicleProvider.vehicles;

    final selectedId =
        vehicles.any((item) {
          return item.id == _selectedVehicleId;
        })
            ? _selectedVehicleId
            : null;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'Kendaraan',
          style: Theme.of(context)
              .textTheme
              .titleSmall,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          key: ValueKey(selectedId),
          initialValue: selectedId,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: 'Pilih kendaraan',
            prefixIcon: const Icon(
              Icons.two_wheeler_rounded,
            ),
            errorText:
                _serverErrors['vehicle_id'],
          ),
          items: vehicles.map((vehicle) {
            return DropdownMenuItem<int>(
              value: vehicle.id,
              child: Text(
                '${vehicle.name} • '
                '${vehicle.plateNumber}',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: isBusy || vehicles.isEmpty
              ? null
              : (value) {
                  setState(() {
                    _selectedVehicleId = value;

                    _serverErrors.remove(
                      'vehicle_id',
                    );

                    if (_serverErrors.isEmpty) {
                      _submitError = null;
                    }
                  });
                },
          validator: _validateVehicle,
        ),
      ],
    );
  }

  // Menampilkan pemilihan tanggal servis.
  Widget _buildDateField(
    BuildContext context,
    bool isBusy,
  ) {
    final theme = Theme.of(context);

    return FormField<DateTime>(
      initialValue: _lastServiceDate,
      validator: _validateServiceDate,
      builder: (field) {
        final error = field.errorText ??
            _serverErrors['last_service_date'];

        return Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Servis terakhir',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            AppCard(
              onTap: isBusy
                  ? null
                  : () {
                      _pickServiceDate(field);
                    },
              borderColor: error != null
                  ? theme.colorScheme.error
                  : null,
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      _lastServiceDate == null
                          ? 'Pilih tanggal servis'
                          : _formatDate(
                              _lastServiceDate!,
                            ),
                      style:
                          theme.textTheme.titleMedium,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                  ),
                ],
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  error,
                  style:
                      theme.textTheme.bodySmall?.copyWith(
                    color:
                        theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // Menampilkan informasi perhitungan jadwal.
  Widget _buildInformation(
    BuildContext context,
  ) {
    final theme = Theme.of(context);

    return AppCard(
      showBorder: false,
      backgroundColor:
          theme.colorScheme.surfaceContainerHighest,
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Jadwal servis berikutnya dihitung '
              'secara otomatis oleh server berdasarkan '
              'tanggal servis terakhir dan interval bulan.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan pesan kesalahan dari backend.
  Widget _buildError(
    BuildContext context,
  ) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      liveRegion: true,
      child: AppCard(
        showBorder: false,
        backgroundColor:
            theme.colorScheme.errorContainer,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color:
                      theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _submitError ??
                        'Jadwal perlu dimuat ulang.',
                    style:
                        theme.textTheme.bodyMedium?.copyWith(
                      color:
                          theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
            if (_provider.requiresRefresh) ...[
              const SizedBox(height: 12),
              Text(
                'Kembali ke daftar dan periksa data '
                'sebelum mencoba menyimpan kembali.',
                style:
                    theme.textTheme.bodySmall?.copyWith(
                  color:
                      theme.colorScheme.onErrorContainer,
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Kembali ke Daftar',
                variant: AppButtonVariant.outlined,
                icon: Icons.arrow_back_rounded,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _serviceTypeController.dispose();
    _intervalController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        _provider,
        _vehicleProvider,
      ]),
      builder: (context, _) {
        final isBusy =
            _isSaving ||
            _provider.isBusy ||
            _vehicleProvider.isBusy;

        final hasVehicles =
            _vehicleProvider.hasLoaded &&
            _vehicleProvider.isNotEmpty &&
            !_vehicleProvider.requiresRefresh;

        final reminderStillExists =
            !_isEditing ||
            _provider.findById(
                  widget.reminder!.id,
                ) !=
                null;

        final canSave =
            !isBusy &&
            _provider.canEdit &&
            hasVehicles &&
            reminderStillExists;

        return PopScope(
          canPop: !isBusy,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                _isEditing
                    ? 'Edit Jadwal Servis'
                    : 'Tambah Jadwal Servis',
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
                      padding:
                          const EdgeInsets.all(20),
                      children: [
                        // Header halaman.
                        Text(
                          'Rawat motor, tetap produktif.',
                          style: theme
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                            fontWeight:
                                FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isEditing
                              ? 'Perbarui jadwal perawatan kendaraanmu.'
                              : 'Atur jadwal servis agar motor tetap prima.',
                          style:
                              theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),

                        // Informasi kondisi kendaraan.
                        if (!hasVehicles) ...[
                          AppCard(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Data kendaraan belum tersedia.',
                                ),
                                const SizedBox(height: 12),
                                AppButton(
                                  label: 'Muat Kendaraan',
                                  icon:
                                      Icons.refresh_rounded,
                                  variant:
                                      AppButtonVariant.outlined,
                                  isLoading:
                                      _vehicleProvider.isLoading,
                                  isDisabled:
                                      _provider.isBusy ||
                                      _vehicleProvider.isSaving,
                                  onPressed:
                                      _vehicleProvider.loadVehicles,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Memilih kendaraan.
                        _buildVehicleDropdown(
                          isBusy,
                        ),
                        const SizedBox(height: 20),

                        // Mengisi jenis servis.
                        AppTextField(
                          label: 'Jenis servis',
                          hint: 'Contoh: Ganti oli mesin',
                          controller:
                              _serviceTypeController,
                          prefixIcon:
                              Icons.build_outlined,
                          maxLength: 100,
                          enabled: !isBusy,
                          textInputAction:
                              TextInputAction.next,
                          errorText:
                              _serverErrors['service_type'],
                          validator:
                              _validateServiceType,
                          onChanged: (_) {
                            _clearFieldError(
                              'service_type',
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        // Memilih tanggal servis terakhir.
                        _buildDateField(
                          context,
                          isBusy,
                        ),
                        const SizedBox(height: 20),

                        // Mengatur interval servis.
                        AppTextField(
                          label: 'Interval servis',
                          hint: 'Contoh: 3',
                          controller:
                              _intervalController,
                          prefixIcon:
                              Icons.event_repeat_rounded,
                          suffixText: 'bulan',
                          helperText:
                              'Minimal 1 dan maksimal 60 bulan.',
                          keyboardType:
                              TextInputType.number,
                          textInputAction:
                              TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter
                                .digitsOnly,
                            LengthLimitingTextInputFormatter(
                              2,
                            ),
                          ],
                          enabled: !isBusy,
                          errorText:
                              _serverErrors['interval_months'],
                          validator: _validateInterval,
                          onChanged: (_) {
                            _clearFieldError(
                              'interval_months',
                            );
                          },
                        ),
                        const SizedBox(height: 20),

                        // Catatan tambahan servis.
                        AppTextField(
                          label: 'Catatan',
                          hint:
                              'Tambahkan catatan perawatan kendaraan.',
                          helperText: 'Opsional',
                          controller:
                              _notesController,
                          prefixIcon:
                              Icons.notes_rounded,
                          keyboardType:
                              TextInputType.multiline,
                          maxLines: 4,
                          maxLength: 1000,
                          enabled: !isBusy,
                          validator: _validateNotes,
                          errorText:
                              _serverErrors['notes'],
                          onChanged: (_) {
                            _clearFieldError('notes');
                          },
                        ),
                        const SizedBox(height: 24),

                        // Informasi perhitungan backend.
                        _buildInformation(context),
                        const SizedBox(height: 24),

                        // Menampilkan kesalahan penyimpanan.
                        if (_submitError != null ||
                            _provider.requiresRefresh) ...[
                          _buildError(context),
                          const SizedBox(height: 16),
                        ],

                        if (!reminderStillExists) ...[
                          Text(
                            'Jadwal servis sudah tidak tersedia.',
                            style: TextStyle(
                              color:
                                  theme.colorScheme.error,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Tombol penyimpanan jadwal.
                        AppButton(
                          label: _isEditing
                              ? 'Simpan Perubahan'
                              : 'Simpan Jadwal',
                          icon: Icons.save_outlined,
                          isLoading: _isSaving,
                          loadingLabel: 'Menyimpan...',
                          isDisabled: !canSave,
                          onPressed: _save,
                        ),
                        const SizedBox(height: 12),

                        // Kembali tanpa menyimpan.
                        AppButton(
                          label: 'Batal',
                          variant:
                              AppButtonVariant.outlined,
                          isDisabled: isBusy,
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),

                        const SizedBox(height: 12),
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