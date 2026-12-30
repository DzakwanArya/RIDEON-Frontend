import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_exception.dart';

import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';

import '../dto/service_history_dto.dart';
import '../dto/service_reminder_dto.dart';

import '../providers/service_reminder_provider.dart';

/// Halaman riwayat penyelesaian servis kendaraan.
class ServiceHistoryPage extends StatefulWidget {
  final ServiceReminderProvider provider;
  final ServiceReminderDto reminder;
  final String vehicleName;

  const ServiceHistoryPage({
    super.key,
    required this.provider,
    required this.reminder,
    required this.vehicleName,
  });

  @override
  State<ServiceHistoryPage> createState() =>
      _ServiceHistoryPageState();
}

class _ServiceHistoryPageState
    extends State<ServiceHistoryPage> {
  late Future<List<ServiceHistoryDto>> _historyFuture;

  @override
  void initState() {
    super.initState();

    _historyFuture = _loadHistory();
  }

  // Mengambil riwayat dari backend.
  Future<List<ServiceHistoryDto>> _loadHistory() {
    return widget.provider.loadHistory(
      widget.reminder.id,
    );
  }

  // Memuat ulang riwayat servis.
  Future<void> _refresh() async {
    final future = _loadHistory();

    setState(() {
      _historyFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // Kesalahan ditampilkan melalui FutureBuilder.
    }
  }

  // Membuat informasi ringkasan riwayat.
  Widget _buildSummary(
    BuildContext context,
    int total,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      backgroundColor: colors.primaryContainer,
      showBorder: false,
      child: Row(
        children: [
          Icon(
            Icons.history_rounded,
            color: colors.onPrimaryContainer,
            size: 40,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  widget.vehicleName,
                  style:
                      theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$total Servis Tercatat',
                  style:
                      theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Membuat kartu riwayat servis.
  Widget _buildHistoryCard(
    BuildContext context,
    ServiceHistoryDto history,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final notes = history.notes?.trim() ?? '';

    return AppCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius:
                      BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.check_circle_outline_rounded,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.reminder.serviceType,
                      style:
                          theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd/MM/yyyy').format(
                        history.serviceDate,
                      ),
                      style:
                          theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const Divider(height: 28),
            Text(
              'Catatan',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(
              notes,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Servis'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang riwayat',
            icon: const Icon(
              Icons.refresh_rounded,
            ),
            onPressed: _refresh,
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<ServiceHistoryDto>>(
          future: _historyFuture,
          builder: (context, snapshot) {
            // Menampilkan loading riwayat.
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: AppLoading(
                  message: 'Memuat riwayat servis...',
                ),
              );
            }

            // Menampilkan kegagalan request.
            if (snapshot.hasError) {
              final error = snapshot.error;

              return Center(
                child: AppErrorState(
                  title: 'Gagal memuat riwayat',
                  description: error is ApiException
                      ? error.message
                      : 'Silakan coba lagi.',
                  onRetry: _refresh,
                ),
              );
            }

            final history = snapshot.data ?? [];

            return Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 800),
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.all(20),
                    children: [
                      _buildSummary(
                        context,
                        history.length,
                      ),
                      const SizedBox(height: 24),

                      // Menampilkan riwayat kosong.
                      if (history.isEmpty)
                        const AppEmptyState(
                          title: 'Belum ada riwayat',
                          description:
                              'Riwayat akan muncul setelah '
                              'kamu menyelesaikan servis.',
                          icon: Icons.history_rounded,
                        )
                      else
                        ...history.map(
                          (item) => Padding(
                            padding:
                                const EdgeInsets.only(
                              bottom: 16,
                            ),
                            child: _buildHistoryCard(
                              context,
                              item,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}