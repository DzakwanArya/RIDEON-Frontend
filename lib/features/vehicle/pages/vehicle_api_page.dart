import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';

import '../../service_reminder/providers/service_reminder_provider.dart';

import '../dto/vehicle_dto.dart';
import '../providers/vehicle_api_provider.dart';

import 'vehicle_api_form_page.dart';

/// Halaman kendaraan yang menggunakan REST API.
class VehicleApiPage extends StatelessWidget {
  const VehicleApiPage({super.key});

  // Memperbarui data kendaraan dan jadwal servis.
  Future<void> _refresh(
    VehicleApiProvider provider,
    ServiceReminderProvider services,
  ) async {
    await Future.wait([
      provider.loadVehicles(),
      services.loadReminders(),
    ]);
  }

  // Membuka halaman tambah atau edit kendaraan.
  Future<void> _openForm(
    BuildContext context,
    VehicleApiProvider provider, {
    VehicleDto? vehicle,
  }) async {
    if (!provider.canEdit) return;

    final success = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VehicleApiFormPage(
          provider: provider,
          vehicle: vehicle,
        ),
      ),
    );

    if (!context.mounted || success != true) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            vehicle == null
                ? 'Kendaraan berhasil ditambahkan.'
                : 'Kendaraan berhasil diperbarui.',
          ),
        ),
      );
  }

  // Menghapus kendaraan setelah konfirmasi.
  Future<void> _delete(
    BuildContext context,
    VehicleApiProvider provider,
    VehicleDto vehicle,
  ) async {
    if (!provider.canDelete) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus kendaraan?'),
          content: Text(
            'Hapus ${vehicle.name}? Kendaraan yang '
            'memiliki jadwal atau riwayat servis '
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
                    Theme.of(dialogContext).colorScheme.error,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final success = await provider.deleteVehicle(
      vehicle.id,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Kendaraan berhasil dihapus.'
                : provider.error ??
                    'Gagal menghapus kendaraan.',
          ),
        ),
      );
  }

  // Membuka jadwal servis berdasarkan ID kendaraan.
  void _openService(
    BuildContext context,
    VehicleDto vehicle,
  ) {
    context.pushNamed(
      AppRoutes.serviceReminderName,
      queryParameters: {
        'vehicleId': vehicle.id.toString(),
      },
    );
  }

  // Menampilkan jumlah kendaraan.
  Widget _buildSummary(
    BuildContext context,
    VehicleApiProvider provider,
  ) {
    final theme = Theme.of(context);

    final isDark =
        theme.brightness == Brightness.dark;

    final accentColor = isDark
        ? AppColors.primaryLight
        : AppColors.primaryDark;

    return AppCard(
      backgroundColor: isDark
          ? AppColors.darkIncomeCard
          : AppColors.lightIncomeCard,
      showBorder: false,
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.two_wheeler_rounded,
              size: 34,
              color: accentColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Kendaraan',
                  style:
                      theme.textTheme.bodyMedium?.copyWith(
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${provider.totalVehicles} Motor',
                  style:
                      theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan ringkasan servis per kendaraan.
  Widget _buildServiceSummary(
    BuildContext context,
    ServiceReminderProvider services,
    VehicleDto vehicle,
  ) {
    final theme = Theme.of(context);

    final reminders = services.remindersForVehicle(
      vehicle.id,
    );

    final urgentCount = reminders.where((item) {
      return item.isDueSoon ||
          item.isDueToday ||
          item.isOverdue;
    }).length;

    final next = reminders.isEmpty
        ? null
        : reminders.first;

    String title;
    String description;

    if (services.isLoading &&
        !services.hasLoaded) {
      title = 'Memuat jadwal servis...';
      description = 'Mengambil data perawatan.';
    } else if (!services.hasLoaded) {
      title = 'Jadwal belum tersedia';
      description = 'Buka jadwal servis untuk mencoba lagi.';
    } else if (services.hasError ||
        services.requiresRefresh) {
      title = '${reminders.length} jadwal servis';
      description = 'Data servis perlu diperbarui.';
    } else if (next == null) {
      title = 'Belum ada jadwal servis';
      description = 'Buat jadwal perawatan motor.';
    } else {
      title = '${reminders.length} jadwal servis';

      description = urgentCount > 0
          ? '$urgentCount jadwal membutuhkan perhatian.'
          : '${next.serviceType} • ${next.countdownLabel}';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            Icons.build_outlined,
            color: urgentCount > 0
                ? theme.colorScheme.error
                : theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan kartu kendaraan.
  Widget _buildVehicleCard(
    BuildContext context,
    VehicleApiProvider provider,
    ServiceReminderProvider services,
    VehicleDto vehicle,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // Identitas kendaraan.
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.two_wheeler_rounded,
                  color: colors.onPrimaryContainer,
                  size: 34,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.name,
                      style:
                          theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle.productionYear == null
                          ? vehicle.brand
                          : '${vehicle.brand} • '
                              '${vehicle.productionYear}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              // Menu tindakan kendaraan.
              PopupMenuButton<String>(
                tooltip: 'Pengaturan ${vehicle.name}',
                enabled: provider.canEdit,
                onSelected: (value) async {
                  if (value == 'edit') {
                    await _openForm(
                      context,
                      provider,
                      vehicle: vehicle,
                    );
                  } else if (value == 'delete') {
                    await _delete(
                      context,
                      provider,
                      vehicle,
                    );
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit kendaraan'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Hapus kendaraan',
                      style: TextStyle(
                        color: colors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Nomor polisi kendaraan.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.badge_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nomor polisi',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        vehicle.plateNumber,
                        style:
                            theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Informasi tahun produksi.
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 20,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Tahun produksi'),
              ),
              Flexible(
                child: Text(
                  vehicle.yearLabel,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const Divider(height: 28),

          // Ringkasan jadwal servis kendaraan.
          _buildServiceSummary(
            context,
            services,
            vehicle,
          ),
          const SizedBox(height: 16),

          // Membuka jadwal servis kendaraan.
          AppButton(
            label: 'Lihat Jadwal Servis',
            icon: Icons.build_outlined,
            onPressed: () {
              _openService(context, vehicle);
            },
          ),
          const SizedBox(height: 12),

          // Membuka form edit kendaraan.
          AppButton(
            label: 'Edit Kendaraan',
            icon: Icons.edit_outlined,
            variant: AppButtonVariant.outlined,
            isDisabled: !provider.canEdit,
            onPressed: () {
              _openForm(
                context,
                provider,
                vehicle: vehicle,
              );
            },
          ),
        ],
      ),
    );
  }

  // Menampilkan pesan kegagalan API.
  Widget _buildErrorBanner(
    BuildContext context,
    VehicleApiProvider provider,
    ServiceReminderProvider services,
  ) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      liveRegion: true,
      child: AppCard(
        backgroundColor: theme.colorScheme.errorContainer,
        showBorder: false,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              provider.error ??
                  services.error ??
                  'Data perlu dimuat ulang.',
              style:
                  theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Muat Ulang',
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.outlined,
              isDisabled:
                  provider.isBusy || services.isBusy,
              onPressed: () {
                _refresh(provider, services);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Menampilkan daftar kendaraan pengguna.
  Widget _buildContent(
    BuildContext context,
    VehicleApiProvider provider,
    ServiceReminderProvider services,
  ) {
    final theme = Theme.of(context);

    if (provider.isLoading && !provider.hasLoaded) {
      return const Center(
        child: AppLoading(
          message: 'Memuat kendaraan...',
        ),
      );
    }

    if (!provider.hasLoaded) {
      return Center(
        child: AppErrorState(
          title: 'Gagal memuat kendaraan',
          description: provider.error,
          onRetry: provider.loadVehicles,
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 800,
        ),
        child: RefreshIndicator(
          onRefresh: () {
            return _refresh(provider, services);
          },
          child: ListView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Partner perjalananmu.',
                style:
                    theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kelola kendaraan dan jadwal perawatanmu.',
              ),
              const SizedBox(height: 24),

              _buildSummary(context, provider),
              const SizedBox(height: 20),

              AppButton(
                label: 'Tambah Kendaraan',
                icon: Icons.add_rounded,
                isDisabled: !provider.canCreate,
                onPressed: () {
                  _openForm(context, provider);
                },
              ),
              const SizedBox(height: 24),

              if (provider.isLoading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 16),
              ],

              if (provider.hasError ||
                  provider.requiresRefresh ||
                  services.hasError ||
                  services.requiresRefresh) ...[
                _buildErrorBanner(
                  context,
                  provider,
                  services,
                ),
                const SizedBox(height: 20),
              ],

              // Kondisi daftar kendaraan kosong.
              if (provider.isEmpty)
                AppEmptyState(
                  title: 'Belum ada kendaraan',
                  description:
                      'Tambahkan motor operasionalmu.',
                  icon: Icons.two_wheeler_rounded,
                  actionLabel: 'Tambah Motor',
                  onAction: provider.canCreate
                      ? () {
                          _openForm(context, provider);
                        }
                      : null,
                )
              else
                ...provider.vehicles.map(
                  (vehicle) => Padding(
                    padding: const EdgeInsets.only(
                      bottom: 16,
                    ),
                    child: _buildVehicleCard(
                      context,
                      provider,
                      services,
                      vehicle,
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
        context.watch<VehicleApiProvider>();

    final services =
        context.watch<ServiceReminderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kendaraan Saya'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang kendaraan',
            onPressed:
                provider.isBusy || services.isBusy
                    ? null
                    : () {
                        _refresh(provider, services);
                      },
            icon: const Icon(
              Icons.refresh_rounded,
            ),
          ),
        ],
      ),
      body: AppLoadingOverlay(
        isLoading: provider.isSaving,
        message: 'Memproses kendaraan...',
        child: SafeArea(
          child: _buildContent(
            context,
            provider,
            services,
          ),
        ),
      ),
    );
  }
}