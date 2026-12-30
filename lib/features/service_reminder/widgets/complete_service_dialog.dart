import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';

import '../dto/service_reminder_dto.dart';

/// Dialog pencatatan penyelesaian servis.
class CompleteServiceDialog extends StatefulWidget {
  final ServiceReminderDto reminder;

  const CompleteServiceDialog({
    super.key,
    required this.reminder,
  });

  @override
  State<CompleteServiceDialog> createState() =>
      _CompleteServiceDialogState();
}

class _CompleteServiceDialogState
    extends State<CompleteServiceDialog> {
  final _formKey = GlobalKey<FormState>();

  final _notesController = TextEditingController();

  late DateTime _serviceDate;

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

  DateTime get _lastServiceDate {
    final date = widget.reminder.lastServiceDate;

    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  @override
  void initState() {
    super.initState();

    _serviceDate = _todayJakarta;
  }

  // Memilih tanggal penyelesaian servis.
  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();

    if (_lastServiceDate.isAfter(_todayJakarta)) {
      return;
    }

    final date = await showDatePicker(
      context: context,
      initialDate: _serviceDate,
      firstDate: _lastServiceDate,
      lastDate: _todayJakarta,
      helpText: 'Pilih tanggal servis',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (!mounted || date == null) {
      return;
    }

    setState(() {
      _serviceDate = date;
    });
  }

  // Memvalidasi catatan servis.
  String? _validateNotes(String? value) {
    final notes = value?.trim() ?? '';

    if (notes.runes.length > 1000) {
      return 'Catatan maksimal 1.000 karakter.';
    }

    return null;
  }

  // Mengembalikan request penyelesaian servis.
  void _submit() {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_serviceDate.isBefore(_lastServiceDate) ||
        _serviceDate.isAfter(_todayJakarta)) {
      return;
    }

    final notes =
        _notesController.text.trim();

    Navigator.of(context).pop(
      CompleteServiceRequestDto(
        serviceDate: _serviceDate,
        notes: notes.isEmpty ? null : notes,
      ),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDateValid =
        !_serviceDate.isBefore(_lastServiceDate) &&
        !_serviceDate.isAfter(_todayJakarta);

    return AlertDialog(
      title: const Text('Selesaikan Servis'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 450,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                // Informasi jenis servis.
                Text(
                  widget.reminder.serviceType,
                  style:
                      theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Catat tanggal servis yang telah dilakukan.',
                  style:
                      theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),

                // Memilih tanggal penyelesaian servis.
                Text(
                  'Tanggal servis',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                AppCard(
                  onTap: _pickDate,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          DateFormat('dd/MM/yyyy').format(
                            _serviceDate,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Catatan penyelesaian servis.
                AppTextField(
                  label: 'Catatan servis',
                  hint: 'Contoh: Oli mesin sudah diganti.',
                  helperText: 'Opsional',
                  controller: _notesController,
                  prefixIcon: Icons.notes_rounded,
                  maxLines: 3,
                  maxLength: 1000,
                  validator: _validateNotes,
                ),
                const SizedBox(height: 16),

                if (!isDateValid) ...[
                  Text(
                    'Tanggal penyelesaian tidak valid.',
                    style: TextStyle(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Informasi pembaruan jadwal.
                Text(
                  'Riwayat akan disimpan dan jadwal servis '
                  'berikutnya diperbarui oleh server.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        AppButton(
          label: 'Batal',
          variant: AppButtonVariant.text,
          fullWidth: false,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        AppButton(
          label: 'Selesaikan',
          icon: Icons.check_rounded,
          fullWidth: false,
          isDisabled: !isDateValid,
          onPressed: _submit,
        ),
      ],
    );
  }
}