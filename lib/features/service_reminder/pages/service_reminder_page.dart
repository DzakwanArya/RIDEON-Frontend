import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../vehicle/models/vehicle_model.dart';
import '../../vehicle/providers/vehicle_provider.dart';

class ServiceReminderPage extends StatefulWidget {
  final String? vehicleId;

  const ServiceReminderPage({
    super.key,
    this.vehicleId,
  });

  @override
  State<ServiceReminderPage> createState() =>
      _ServiceReminderPageState();
}

class _ServiceReminderPageState
    extends State<ServiceReminderPage> {
  String? _selectedVehicleId;

  @override
  void initState() {
    super.initState();

    _selectedVehicleId = widget.vehicleId;
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Menentukan warna status service.
  Color _statusColor(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.safe:
        return const Color(0xFF14532D);
      case ServiceStatus.upcoming:
        return const Color(0xFF92400E);
      case ServiceStatus.dueToday:
        return const Color(0xFF9A3412);
      case ServiceStatus.overdue:
        return const Color(0xFF991B1B);
    }
  }

  // Mencatat service yang telah dilakukan.
  Future<void> _recordService(
    VehicleProvider provider,
    VehicleModel vehicle,
  ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateUtils.dateOnly(vehicle.lastServiceDate),
      lastDate: DateTime.now(),
      helpText: 'Pilih tanggal service',
    );

    if (date == null || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Catat service?'),
        content: Text(
          'Service ${vehicle.name} pada ${_formatDate(date)} '
          'akan dicatat. Jadwal berikutnya diperbarui otomatis.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await provider.recordService(vehicle.id, date);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Service berhasil dicatat.'
              : provider.error ?? 'Gagal mencatat service.',
        ),
      ),
    );
  }

  // Kartu countdown service.
  Widget _buildCountdown(VehicleModel vehicle) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _statusColor(vehicle.serviceStatus),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.build_circle_outlined,
            color: Colors.white,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            vehicle.statusLabel,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            vehicle.daysRemaining.abs().toString(),
            style: theme.textTheme.displayLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            vehicle.daysRemaining < 0
                ? 'Hari terlambat'
                : vehicle.daysRemaining == 0
                    ? 'Service hari ini'
                    : 'Hari menuju service',
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: vehicle.serviceProgress,
              minHeight: 8,
              color: Colors.white,
              backgroundColor: Colors.white24,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Jadwal: ${_formatDate(vehicle.nextServiceDate)}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VehicleProvider>();
    final theme = Theme.of(context);

    VehicleModel? selected = provider.primaryVehicle;

    for (final item in provider.vehicles) {
      if (item.id == _selectedVehicleId) {
        selected = item;
        break;
      }
    }

    final vehicle = selected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Reminder'),
      ),
      body: SafeArea(
        child: provider.isLoading && !provider.hasLoaded
            ? const Center(
                child: AppLoading(
                  message: 'Memuat jadwal service...',
                ),
              )
            : !provider.hasLoaded
                ? Center(
                    child: AppErrorState(
                      title: 'Gagal memuat jadwal',
                      description: provider.error,
                      onRetry: provider.loadVehicles,
                    ),
                  )
                : vehicle == null
                    ? Center(
                        child: AppEmptyState(
                          title: 'Belum ada kendaraan',
                          description:
                              'Tambahkan kendaraan untuk '
                              'membuat jadwal service.',
                          icon: Icons.build_outlined,
                          actionLabel: 'Tambah Kendaraan',
                          onAction: () {
                            context.pushNamed(AppRoutes.vehicleName);
                          },
                        ),
                      )
                    : Center(
                        child: ConstrainedBox(
                          constraints:
                              const BoxConstraints(maxWidth: 800),
                          child: RefreshIndicator(
                            onRefresh: provider.loadVehicles,
                            child: ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(20),
                              children: [
                                Text(
                                  'Motor sehat, cuan lancar.',
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Jangan lewatkan jadwal '
                                  'perawatan kendaraanmu.',
                                ),
                                const SizedBox(height: 24),

                                // Memilih kendaraan.
                                DropdownButtonFormField<String>(
                                  key: ValueKey(vehicle.id),
                                  initialValue: vehicle.id,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Kendaraan',
                                    prefixIcon: Icon(
                                      Icons.two_wheeler_rounded,
                                    ),
                                  ),
                                  items: provider.vehicles.map((item) {
                                    return DropdownMenuItem(
                                      value: item.id,
                                      child: Text(item.name),
                                    );
                                  }).toList(),
                                  onChanged: provider.isSaving
                                      ? null
                                      : (value) {
                                          setState(() {
                                            _selectedVehicleId = value;
                                          });
                                        },
                                ),
                                const SizedBox(height: 24),
                                _buildCountdown(vehicle),
                                const SizedBox(height: 24),

                                // Detail jadwal service.
                                AppCard(
                                  child: Column(
                                    children: [
                                      _detailRow(
                                        'Service terakhir',
                                        _formatDate(
                                          vehicle.lastServiceDate,
                                        ),
                                        Icons.history_rounded,
                                      ),
                                      const Divider(),
                                      _detailRow(
                                        'Interval service',
                                        '${vehicle.serviceIntervalMonths} bulan',
                                        Icons.timelapse_rounded,
                                      ),
                                      const Divider(),
                                      _detailRow(
                                        'Service berikutnya',
                                        _formatDate(
                                          vehicle.nextServiceDate,
                                        ),
                                        Icons.event_available,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                AppButton(
                                  label: 'Tandai Sudah Service',
                                  icon: Icons.check_circle_outline,
                                  isLoading: provider.isSaving,
                                  isDisabled: !provider.canEdit,
                                  onPressed: () {
                                    _recordService(provider, vehicle);
                                  },
                                ),
                                const SizedBox(height: 28),

                                // Riwayat service.
                                Text(
                                  'Riwayat service',
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                if (vehicle.serviceHistory.isEmpty)
                                  const AppEmptyState(
                                    title: 'Belum ada riwayat',
                                    description:
                                        'Service yang dicatat '
                                        'akan muncul di sini.',
                                    icon: Icons.history_rounded,
                                  )
                                else
                                  ...vehicle.serviceHistory.map((date) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: AppCard(
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.check_circle,
                                              color: Color(0xFF22C55E),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text('Service motor'),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    _formatDate(date),
                                                    style: theme
                                                        .textTheme.bodySmall,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Text('Selesai'),
                                          ],
                                        ),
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
  }
}