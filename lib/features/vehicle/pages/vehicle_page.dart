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
import '../models/vehicle_model.dart';
import '../providers/vehicle_provider.dart';
import 'vehicle_form_page.dart';

class VehiclePage extends StatelessWidget {
  const VehiclePage({super.key});

  // Membuka form tambah atau edit kendaraan.
  Future<void> _openForm(
    BuildContext context,
    VehicleProvider provider, {
    VehicleModel? vehicle,
  }) async {
    final success = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VehicleFormPage(
          provider: provider,
          vehicle: vehicle,
        ),
      ),
    );

    if (!context.mounted || success != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kendaraan berhasil disimpan.'),
      ),
    );
  }

  // Menghapus kendaraan dengan konfirmasi.
  Future<void> _delete(
    BuildContext context,
    VehicleProvider provider,
    VehicleModel vehicle,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus kendaraan?'),
        content: Text(
          '${vehicle.name} beserta riwayat service akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final success = await provider.deleteVehicle(vehicle.id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Kendaraan berhasil dihapus.'
              : provider.error ?? 'Gagal menghapus kendaraan.',
        ),
      ),
    );
  }

  // Menampilkan kartu kendaraan.
  Widget _vehicleCard(
    BuildContext context,
    VehicleProvider provider,
    VehicleModel vehicle,
  ) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFBBF7D0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.two_wheeler_rounded,
                  color: Color(0xFF14532D),
                  size: 34,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${vehicle.brand} • ${vehicle.year}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              // Menu pengaturan kendaraan.
              PopupMenuButton<String>(
                enabled: provider.canEdit,
                onSelected: (value) async {
                  if (value == 'edit') {
                    await _openForm(
                      context,
                      provider,
                      vehicle: vehicle,
                    );
                  } else if (value == 'delete') {
                    await _delete(context, provider, vehicle);
                  } else if (value == 'primary') {
                    final success =
                        await provider.setPrimary(vehicle.id);

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Kendaraan utama diperbarui.'
                              : 'Gagal memperbarui kendaraan.',
                        ),
                      ),
                    );
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit kendaraan'),
                  ),
                  if (!vehicle.isPrimary)
                    const PopupMenuItem(
                      value: 'primary',
                      child: Text('Jadikan kendaraan utama'),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Hapus kendaraan'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            vehicle.plateNumber,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          if (vehicle.isPrimary) ...[
            const SizedBox(height: 8),
            const Chip(
              avatar: Icon(Icons.star_rounded, size: 18),
              label: Text('Kendaraan utama'),
            ),
          ],
          const Divider(height: 28),
          Text(
            'Service berikutnya',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          Text(
            DateFormat('dd/MM/yyyy').format(vehicle.nextServiceDate),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            vehicle.countdownLabel,
            style: TextStyle(
              color: vehicle.daysRemaining <= 7
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Lihat Jadwal Service',
            variant: AppButtonVariant.outlined,
            icon: Icons.build_outlined,
            onPressed: () {
              context.pushNamed(
                AppRoutes.serviceReminderName,
                queryParameters: {'vehicleId': vehicle.id},
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VehicleProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kendaraan Saya'),
      ),
      body: SafeArea(
        child: provider.isLoading && !provider.hasLoaded
            ? const Center(
                child: AppLoading(
                  message: 'Memuat kendaraan...',
                ),
              )
            : !provider.hasLoaded
                ? Center(
                    child: AppErrorState(
                      title: 'Gagal memuat kendaraan',
                      description: provider.error,
                      onRetry: provider.loadVehicles,
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: RefreshIndicator(
                        onRefresh: provider.loadVehicles,
                        child: ListView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(20),
                          children: [
                            Text(
                              'Partner perjalananmu.',
                              style: theme.textTheme.headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${provider.totalVehicles} kendaraan terdaftar',
                            ),
                            const SizedBox(height: 24),
                            AppButton(
                              label: 'Tambah Kendaraan',
                              icon: Icons.add_rounded,
                              isDisabled: !provider.canEdit,
                              onPressed: () {
                                _openForm(context, provider);
                              },
                            ),
                            const SizedBox(height: 24),
                            if (provider.error != null) ...[
                              Text(
                                provider.error!,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (provider.vehicles.isEmpty)
                              AppEmptyState(
                                title: 'Belum ada kendaraan',
                                description:
                                    'Tambahkan motor operasional '
                                    'untuk mengatur jadwal service.',
                                icon: Icons.two_wheeler_rounded,
                                actionLabel: 'Tambah Motor',
                                onAction: provider.canEdit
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
                                  child: _vehicleCard(
                                    context,
                                    provider,
                                    vehicle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }
}