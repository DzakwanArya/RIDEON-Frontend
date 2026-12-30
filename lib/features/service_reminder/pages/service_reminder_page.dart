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

import '../../vehicle/providers/vehicle_api_provider.dart';

import '../dto/service_reminder_dto.dart';
import '../providers/service_reminder_provider.dart';
import '../widgets/complete_service_dialog.dart';

import 'service_history_page.dart';
import 'service_reminder_form_page.dart';

/// Halaman pengelolaan jadwal servis dari backend.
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
  int? _selectedVehicleId;

  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();

    // Membaca ID kendaraan dari parameter route.
    _selectedVehicleId = int.tryParse(
      widget.vehicleId ?? '',
    );
  }

  // Mengubah format tanggal servis.
  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Menentukan warna status berdasarkan response backend.
  Color _statusColor(
    BuildContext context,
    ServiceReminderDto reminder,
  ) {
    final theme = Theme.of(context);
    final isDark =
        theme.brightness == Brightness.dark;

    if (reminder.isOverdue ||
        reminder.isDueToday) {
      return theme.colorScheme.error;
    }

    if (reminder.isDueSoon) {
      return isDark
          ? const Color(0xFFFCD34D)
          : const Color(0xFF92400E);
    }

    if (reminder.isUpcoming) {
      return isDark
          ? const Color(0xFF86EFAC)
          : const Color(0xFF15803D);
    }

    return theme.colorScheme.onSurfaceVariant;
  }

  // Memeriksa kesiapan data kendaraan.
  bool _vehiclesReady(
    VehicleApiProvider vehicles,
  ) {
    return vehicles.hasLoaded &&
        vehicles.isNotEmpty &&
        !vehicles.isBusy &&
        !vehicles.requiresRefresh;
  }

  // Memuat ulang data servis dan kendaraan.
  Future<void> _refresh(
    ServiceReminderProvider provider,
    VehicleApiProvider vehicles,
  ) async {
    await Future.wait([
      provider.loadReminders(),
      vehicles.loadVehicles(),
    ]);
  }

  // Membuka form jadwal servis.
  Future<void> _openForm(
    ServiceReminderProvider provider,
    VehicleApiProvider vehicles, {
    ServiceReminderDto? reminder,
  }) async {
    if (!provider.canEdit ||
        !_vehiclesReady(vehicles)) {
      return;
    }

    final success = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ServiceReminderFormPage(
          provider: provider,
          vehicleProvider: vehicles,
          reminder: reminder,
          initialVehicleId:
              _selectedVehicleId,
        ),
      ),
    );

    if (!mounted || success != true) {
      return;
    }

    _showMessage(
      reminder == null
          ? 'Jadwal servis berhasil ditambahkan.'
          : 'Jadwal servis berhasil diperbarui.',
    );
  }

  // Menampilkan pesan hasil operasi.
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  // Menghapus jadwal setelah konfirmasi.
  Future<void> _delete(
    ServiceReminderProvider provider,
    ServiceReminderDto reminder,
  ) async {
    if (!provider.canDelete) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Hapus jadwal servis?',
          ),
          content: Text(
            'Hapus jadwal ${reminder.serviceType}? '
            'Jadwal yang memiliki riwayat servis '
            'tidak dapat dihapus.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: TextButton.styleFrom(
                foregroundColor:
                    Theme.of(dialogContext)
                        .colorScheme
                        .error,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    final success = await provider.deleteReminder(
      reminder.id,
    );

    if (!mounted) return;

    _showMessage(
      success
          ? 'Jadwal servis berhasil dihapus.'
          : provider.error ??
              'Gagal menghapus jadwal servis.',
    );
  }

  // Mencatat servis yang telah dilakukan.
  Future<void> _complete(
    ServiceReminderProvider provider,
    ServiceReminderDto reminder,
  ) async {
    if (!provider.canEdit) {
      return;
    }

    final request =
        await showDialog<CompleteServiceRequestDto>(
      context: context,
      builder: (_) {
        return CompleteServiceDialog(
          reminder: reminder,
        );
      },
    );

    if (!mounted || request == null) {
      return;
    }

    final success = await provider.completeService(
      reminder.id,
      request,
    );

    if (!mounted) return;

    _showMessage(
      success
          ? 'Servis berhasil dicatat. Jadwal diperbarui.'
          : provider.error ??
              'Gagal menyelesaikan servis.',
    );
  }

  // Membuka riwayat berdasarkan ID pengingat.
  void _openHistory(
    ServiceReminderProvider provider,
    VehicleApiProvider vehicles,
    ServiceReminderDto reminder,
  ) {
    final vehicle = vehicles.findById(
      reminder.vehicleId,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceHistoryPage(
          provider: provider,
          reminder: reminder,
          vehicleName:
              vehicle?.name ?? 'Kendaraan',
        ),
      ),
    );
  }

  // Membuat kartu statistik servis.
  Widget _buildStatistic(
    BuildContext context, {
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 26,
          ),
          const SizedBox(height: 12),
          Text(
            count.toString(),
            style:
                theme.textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // Menampilkan statistik seluruh jadwal servis.
  Widget _buildStatistics(
    BuildContext context,
    ServiceReminderProvider provider,
  ) {
    final theme = Theme.of(context);

    final isDark =
        theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;

        final columns =
            constraints.maxWidth >= 280 ? 2 : 1;

        final width =
            (constraints.maxWidth -
                    spacing * (columns - 1)) /
                columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: width,
              child: _buildStatistic(
                context,
                label: 'Aman',
                count: provider.upcomingCount,
                icon:
                    Icons.check_circle_outline_rounded,
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(
              width: width,
              child: _buildStatistic(
                context,
                label: 'Segera Servis',
                count: provider.dueSoonCount,
                icon: Icons.schedule_rounded,
                color: isDark
                    ? const Color(0xFFFCD34D)
                    : const Color(0xFF92400E),
              ),
            ),
            SizedBox(
              width: width,
              child: _buildStatistic(
                context,
                label: 'Hari Ini',
                count: provider.dueTodayCount,
                icon:
                    Icons.notifications_active_outlined,
                color: theme.colorScheme.tertiary,
              ),
            ),
            SizedBox(
              width: width,
              child: _buildStatistic(
                context,
                label: 'Terlambat',
                count: provider.overdueCount,
                icon: Icons.warning_amber_rounded,
                color: theme.colorScheme.error,
              ),
            ),
          ],
        );
      },
    );
  }

  // Menampilkan filter kendaraan dan status.
  Widget _buildFilters(
    VehicleApiProvider vehicles,
  ) {
    final selectedId =
        vehicles.findById(
                  _selectedVehicleId ?? 0,
                ) !=
                null
            ? _selectedVehicleId!
            : 0;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int>(
          key: ValueKey(selectedId),
          initialValue: selectedId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Kendaraan',
            prefixIcon:
                Icon(Icons.two_wheeler_rounded),
          ),
          items: [
            const DropdownMenuItem(
              value: 0,
              child: Text('Semua kendaraan'),
            ),
            ...vehicles.vehicles.map(
              (vehicle) {
                return DropdownMenuItem(
                  value: vehicle.id,
                  child: Text(
                    '${vehicle.name} • '
                    '${vehicle.plateNumber}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedVehicleId =
                  value == 0 ? null : value;
            });
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _selectedStatus,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Status servis',
            prefixIcon: Icon(
              Icons.filter_list_rounded,
            ),
          ),
          items: const [
            DropdownMenuItem(
              value: 'all',
              child: Text('Semua status'),
            ),
            DropdownMenuItem(
              value: 'upcoming',
              child: Text('Aman'),
            ),
            DropdownMenuItem(
              value: 'due_soon',
              child: Text('Segera servis'),
            ),
            DropdownMenuItem(
              value: 'due_today',
              child: Text('Servis hari ini'),
            ),
            DropdownMenuItem(
              value: 'overdue',
              child: Text('Terlambat'),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              _selectedStatus = value;
            });
          },
        ),
      ],
    );
  }

  // Menampilkan kartu jadwal servis.
  Widget _buildReminderCard(
    BuildContext context,
    ServiceReminderProvider provider,
    VehicleApiProvider vehicles,
    ServiceReminderDto reminder,
  ) {
    final theme = Theme.of(context);

    final color = _statusColor(
      context,
      reminder,
    );

    final vehicle = vehicles.findById(
      reminder.vehicleId,
    );

    final notes = reminder.notes?.trim() ?? '';

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // Informasi kendaraan dan jenis servis.
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius:
                      BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.build_outlined,
                  size: 28,
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.serviceType,
                      style:
                          theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle == null
                          ? 'Kendaraan #${reminder.vehicleId}'
                          : '${vehicle.name} • '
                              '${vehicle.plateNumber}',
                      style:
                          theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              // Menu edit dan hapus jadwal.
              PopupMenuButton<String>(
                enabled: provider.canEdit,
                tooltip: 'Pengaturan jadwal servis',
                onSelected: (value) async {
                  if (value == 'edit') {
                    await _openForm(
                      provider,
                      vehicles,
                      reminder: reminder,
                    );
                  } else if (value == 'delete') {
                    await _delete(
                      provider,
                      reminder,
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit',
                    enabled: _vehiclesReady(vehicles),
                    child: const Text('Edit Jadwal'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Hapus Jadwal'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Countdown berdasarkan perhitungan backend.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.statusLabel,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  reminder.countdownLabel,
                  style:
                      theme.textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Servis berikutnya: '
                  '${_formatDate(reminder.nextServiceDate)}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Informasi jadwal servis.
          _buildDetail(
            context,
            'Servis terakhir',
            _formatDate(reminder.lastServiceDate),
          ),
          const SizedBox(height: 10),
          _buildDetail(
            context,
            'Interval servis',
            '${reminder.intervalMonths} bulan',
          ),

          if (notes.isNotEmpty) ...[
            const Divider(height: 28),
            Text(
              'Catatan',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(notes),
          ],

          const SizedBox(height: 20),

          // Menyelesaikan servis.
          AppButton(
            label: 'Selesaikan Servis',
            icon: Icons.check_circle_outline_rounded,
            isDisabled: !provider.canEdit,
            onPressed: () {
              _complete(
                provider,
                reminder,
              );
            },
          ),
          const SizedBox(height: 12),

          // Membuka riwayat servis.
          AppButton(
            label: 'Lihat Riwayat',
            variant: AppButtonVariant.outlined,
            icon: Icons.history_rounded,
            isDisabled: provider.isBusy,
            onPressed: () {
              _openHistory(
                provider,
                vehicles,
                reminder,
              );
            },
          ),
        ],
      ),
    );
  }

  // Menampilkan detail informasi jadwal.
  Widget _buildDetail(
    BuildContext context,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style:
                theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // Menampilkan pesan kesalahan API.
  Widget _buildErrorBanner(
    BuildContext context,
    ServiceReminderProvider provider,
    VehicleApiProvider vehicles,
  ) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      liveRegion: true,
      child: AppCard(
        backgroundColor:
            theme.colorScheme.errorContainer,
        showBorder: false,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              provider.error ??
                  vehicles.error ??
                  'Data perlu diperbarui.',
              style:
                  theme.textTheme.bodyMedium?.copyWith(
                color:
                    theme.colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Muat Ulang',
              icon: Icons.refresh_rounded,
              variant:
                  AppButtonVariant.outlined,
              isDisabled:
                  provider.isBusy ||
                  vehicles.isBusy,
              onPressed: () {
                _refresh(
                  provider,
                  vehicles,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Menampilkan halaman utama pengingat servis.
  Widget _buildContent(
    BuildContext context,
    ServiceReminderProvider provider,
    VehicleApiProvider vehicles,
  ) {
    final theme = Theme.of(context);

    if (provider.isLoading &&
        !provider.hasLoaded) {
      return const Center(
        child: AppLoading(
          message: 'Memuat jadwal servis...',
        ),
      );
    }

    if (!provider.hasLoaded) {
      return Center(
        child: AppErrorState(
          title: 'Gagal memuat jadwal servis',
          description: provider.error,
          onRetry: () {
            _refresh(provider, vehicles);
          },
        ),
      );
    }

    final effectiveVehicleId =
        vehicles.findById(
                  _selectedVehicleId ?? 0,
                ) !=
                null
            ? _selectedVehicleId
            : null;

    // Memfilter daftar berdasarkan pilihan pengguna.
    final filtered = provider
        .remindersForVehicle(
          effectiveVehicleId,
        )
        .where((item) {
          return _selectedStatus == 'all' ||
              item.status == _selectedStatus;
        })
        .toList();

    final canCreate =
        provider.canCreate &&
        _vehiclesReady(vehicles);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 800,
        ),
        child: RefreshIndicator(
          onRefresh: () {
            return _refresh(
              provider,
              vehicles,
            );
          },
          child: ListView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding:
                const EdgeInsets.all(20),
            children: [
              // Header halaman.
              Text(
                'Motor sehat, cuan lancar.',
                style:
                    theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kelola jadwal perawatan kendaraanmu.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              // Statistik seluruh jadwal.
              _buildStatistics(
                context,
                provider,
              ),
              const SizedBox(height: 24),

              // Tombol tambah jadwal.
              AppButton(
                label: 'Tambah Jadwal Servis',
                icon: Icons.add_rounded,
                isDisabled: !canCreate,
                onPressed: () {
                  _openForm(
                    provider,
                    vehicles,
                  );
                },
              ),
              const SizedBox(height: 24),

              if (provider.isLoading ||
                  vehicles.isLoading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 16),
              ],

              // Pesan kegagalan atau data yang perlu diperbarui.
              if (provider.hasError ||
                  provider.requiresRefresh ||
                  vehicles.hasError ||
                  vehicles.requiresRefresh) ...[
                _buildErrorBanner(
                  context,
                  provider,
                  vehicles,
                ),
                const SizedBox(height: 20),
              ],

              // Kondisi belum memiliki kendaraan.
              if (vehicles.hasLoaded &&
                  vehicles.isEmpty) ...[
                AppCard(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.two_wheeler_rounded,
                        size: 36,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Tambahkan kendaraan terlebih dahulu.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Kelola Kendaraan',
                        icon: Icons.add_rounded,
                        variant:
                            AppButtonVariant.outlined,
                        onPressed: () {
                          context.pushNamed(
                            AppRoutes.vehicleName,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Filter jadwal servis.
              _buildFilters(vehicles),
              const SizedBox(height: 24),

              Text(
                'Jadwal Servis (${filtered.length})',
                style:
                    theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),

              // Menampilkan kondisi daftar kosong.
              if (filtered.isEmpty)
                AppEmptyState(
                  title: provider.isEmpty
                      ? 'Belum ada jadwal servis'
                      : 'Jadwal tidak ditemukan',
                  description: provider.isEmpty
                      ? 'Buat jadwal perawatan kendaraanmu.'
                      : 'Tidak ada jadwal sesuai filter.',
                  icon: Icons.build_outlined,
                  actionLabel: provider.isEmpty
                      ? 'Tambah Jadwal'
                      : 'Reset Filter',
                  onAction: provider.isEmpty
                      ? canCreate
                          ? () {
                              _openForm(
                                provider,
                                vehicles,
                              );
                            }
                          : null
                      : () {
                          setState(() {
                            _selectedVehicleId = null;
                            _selectedStatus = 'all';
                          });
                        },
                )
              else
                ...filtered.map(
                  (reminder) => Padding(
                    padding:
                        const EdgeInsets.only(
                      bottom: 16,
                    ),
                    child: _buildReminderCard(
                      context,
                      provider,
                      vehicles,
                      reminder,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        context.watch<ServiceReminderProvider>();

    final vehicles =
        context.watch<VehicleApiProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Reminder'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang jadwal servis',
            onPressed:
                provider.isBusy || vehicles.isBusy
                    ? null
                    : () {
                        _refresh(
                          provider,
                          vehicles,
                        );
                      },
            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
        ],
      ),
      body: AppLoadingOverlay(
        isLoading: provider.isSaving,
        message: 'Memproses jadwal servis...',
        child: SafeArea(
          child: _buildContent(
            context,
            provider,
            vehicles,
          ),
        ),
      ),
    );
  }
}