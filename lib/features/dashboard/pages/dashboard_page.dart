import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/money_formatter.dart';

import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/bento_card.dart';

import '../../profile/providers/profile_provider.dart';

import '../../reports/models/financial_report_model.dart';
import '../../reports/widgets/report_bar_chart.dart';

import '../../service_reminder/providers/service_reminder_provider.dart';

import '../../vehicle/providers/vehicle_api_provider.dart';

import '../dto/dashboard_dto.dart';
import '../providers/dashboard_provider.dart';

import '../widgets/dashboard_balance_card.dart';
import '../widgets/dashboard_quick_actions.dart';

/// Dashboard utama RIDEON dari REST API.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  // Mengambil waktu berdasarkan WIB.
  DateTime get _nowJakarta =>
      DateTime.now().toUtc().add(
        const Duration(hours: 7),
      );

  // Menentukan sapaan berdasarkan waktu.
  String _greeting() {
    final hour = _nowJakarta.hour;

    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';

    return 'Selamat malam';
  }

  // Membuat judul bagian Dashboard.
  Widget _sectionTitle(
    BuildContext context,
    String title,
  ) {
    return Text(
      title,
      style:
          Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
      ),
    );
  }

  // Menampilkan profil pengguna.
  Widget _buildHeader(
    BuildContext context,
    ProfileProvider provider,
  ) {
    final theme = Theme.of(context);
    final profile = provider.profile;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text('${_greeting()}, 👋'),
              const SizedBox(height: 4),
              Text(
                !provider.hasLoaded ||
                        profile.name == 'Driver RIDEON'
                    ? 'Sobat RIDEON'
                    : profile.firstName,
                style:
                    theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                DateFormat('dd/MM/yyyy').format(
                  _nowJakarta,
                ),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () {
            context.goNamed(
              AppRoutes.profileName,
            );
          },
          child: CircleAvatar(
            radius: 26,
            backgroundColor:
                AppColors.primary.withValues(alpha: 0.15),
            child: Text(
              profile.initials,
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Menampilkan ringkasan saldo dari backend.
  Widget _buildSummaryGrid(
    BuildContext context,
    DashboardDto data,
    bool isStale,
  ) {
    final reminder = data.nextService;

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;

        final columns =
            constraints.maxWidth >= 320 ? 2 : 1;

        final width =
            (constraints.maxWidth -
                    spacing * (columns - 1)) /
                columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            // Total pendapatan order.
            BentoCard(
              width: width,
              title: 'Pendapatan',
              value: MoneyFormatter.currency(
                data.totalOrderIncome,
              ),
              subtitle: 'Penghasilan order',
              icon: Icons.trending_up_rounded,
              variant: BentoCardVariant.income,
              valueFontSize: 20,
              onTap: () {
                context.goNamed(
                  AppRoutes.incomeName,
                );
              },
            ),

            // Total pengeluaran.
            BentoCard(
              width: width,
              title: 'Pengeluaran',
              value: MoneyFormatter.currency(
                data.totalExpense,
              ),
              subtitle: 'Biaya operasional',
              icon: Icons.trending_down_rounded,
              variant: BentoCardVariant.expense,
              valueFontSize: 20,
              onTap: () {
                context.goNamed(
                  AppRoutes.expenseName,
                );
              },
            ),

            // Total tip customer.
            BentoCard(
              width: width,
              title: 'Tip Customer',
              value: MoneyFormatter.currency(
                data.totalTip,
              ),
              subtitle: 'Penghasilan tambahan',
              icon:
                  Icons.volunteer_activism_outlined,
              variant: BentoCardVariant.tip,
              valueFontSize: 20,
              onTap: () {
                context.goNamed(
                  AppRoutes.incomeName,
                );
              },
            ),

            // Jadwal servis terdekat dari backend.
            BentoCard(
              width: width,
              title: 'Service Motor',
              value: isStale
                  ? 'Perlu diperbarui'
                  : reminder?.countdownLabel ??
                      'Belum diatur',
              subtitle:
                  reminder?.serviceType ??
                  'Jadwal perawatan',
              icon: Icons.build_outlined,
              variant: BentoCardVariant.service,
              valueFontSize: 18,
              onTap: () {
                context.pushNamed(
                  AppRoutes.serviceReminderName,
                );
              },
            ),
          ],
        );
      },
    );
  }

  // Menampilkan grafik tujuh hari dari Dashboard API.
  Widget _buildWeeklyChart(
    DashboardDto data,
  ) {
    final points = data.weeklySeries.map((item) {
      return ReportChartPoint(
        label: DateFormat('dd/MM').format(
          item.date,
        ),
        income: item.totalIncome.rupiah,
        expense: item.totalExpense.rupiah,
      );
    }).toList();

    return ReportBarChart(
      points: points,
    );
  }

  // Menampilkan ringkasan kendaraan pengguna.
  Widget _buildVehicle(
    BuildContext context,
    VehicleApiProvider provider,
  ) {
    final theme = Theme.of(context);

    final isDark =
        theme.brightness == Brightness.dark;

    final accentColor = isDark
        ? AppColors.primaryLight
        : AppColors.primaryDark;

    final title =
        provider.isLoading && !provider.hasLoaded
            ? 'Memuat kendaraan...'
            : !provider.hasLoaded
                ? 'Kendaraan belum tersedia'
                : provider.isEmpty
                    ? 'Tambah kendaraan'
                    : '${provider.totalVehicles} kendaraan terdaftar';

    return AppCard(
      onTap: () {
        context.pushNamed(
          AppRoutes.vehicleName,
        );
      },
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color:
                  accentColor.withValues(alpha: 0.12),
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.two_wheeler_rounded,
              size: 32,
              color: accentColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  provider.hasError ||
                          provider.requiresRefresh
                      ? 'Data kendaraan perlu diperbarui.'
                      : 'Kelola motor operasionalmu.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
          ),
        ],
      ),
    );
  }

  // Menampilkan peringatan jadwal servis terdekat.
  Widget _buildServiceAlert(
    BuildContext context,
    DashboardDto data,
    VehicleApiProvider vehicles,
  ) {
    final theme = Theme.of(context);
    final reminder = data.nextService;

    if (reminder == null) {
      return const SizedBox.shrink();
    }

    final vehicle = vehicles.findById(
      reminder.vehicleId,
    );

    return AppCard(
      showBorder: false,
      backgroundColor:
          theme.colorScheme.errorContainer,
      onTap: () {
        context.pushNamed(
          AppRoutes.serviceReminderName,
          queryParameters: {
            'vehicleId':
                reminder.vehicleId.toString(),
          },
        );
      },
      child: Row(
        children: [
          Icon(
            Icons.notifications_active_outlined,
            color:
                theme.colorScheme.onErrorContainer,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.statusLabel,
                  style:
                      theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color:
                        theme.colorScheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${vehicle?.name ?? 'Kendaraan'} • '
                  '${reminder.serviceType}',
                  style:
                      theme.textTheme.bodySmall?.copyWith(
                    color:
                        theme.colorScheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reminder.countdownLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color:
                        theme.colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color:
                theme.colorScheme.onErrorContainer,
          ),
        ],
      ),
    );
  }

  // Menampilkan aktivitas terbaru dari Dashboard API.
  Widget _buildActivities(
    BuildContext context,
    DashboardDto data,
  ) {
    final theme = Theme.of(context);

    final activities =
        data.recentTransactions;

    if (activities.isEmpty) {
      return AppCard(
        child: Column(
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 44,
            ),
            const SizedBox(height: 12),
            const Text('Belum ada transaksi'),
            const SizedBox(height: 8),
            const Text(
              'Mulai catat pendapatan dan pengeluaranmu.',
              textAlign: TextAlign.center,
            ),
            TextButton.icon(
              onPressed: () {
                context.goNamed(
                  AppRoutes.incomeName,
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Catat Pendapatan',
              ),
            ),
          ],
        ),
      );
    }

    // Menampilkan aktivitas sesuai urutan backend.
    return Column(
      children: activities.take(5).map((item) {
        final isDark =
            theme.brightness == Brightness.dark;

        final color = item.isIncome
            ? isDark
                ? const Color(0xFF86EFAC)
                : const Color(0xFF15803D)
            : isDark
                ? const Color(0xFFDDD6FE)
                : const Color(0xFF6D28D9);

        return Padding(
          key: ValueKey(item.uniqueKey),
          padding: const EdgeInsets.only(
            bottom: 12,
          ),
          child: AppCard(
            onTap: () {
              context.goNamed(
                item.isIncome
                    ? AppRoutes.incomeName
                    : AppRoutes.expenseName,
              );
            },
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color:
                        color.withValues(alpha: 0.15),
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                  child: Icon(
                    item.isIncome
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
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
                        item.displayTitle,
                        style:
                            theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.typeLabel} • '
                        '${DateFormat('dd/MM/yyyy').format(item.date)}',
                        style:
                            theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.isIncome ? '+' : '-'}'
                        '${MoneyFormatter.currency(item.amount)}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // Menampilkan kesalahan pengambilan Dashboard.
  Widget _buildError(
    BuildContext context,
    DashboardProvider provider,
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
            Text(
              provider.error ??
                  'Ringkasan Dashboard belum tersedia.',
              style: TextStyle(
                color:
                    theme.colorScheme.onErrorContainer,
              ),
            ),
            if (provider.hasLoaded) ...[
              const SizedBox(height: 8),
              Text(
                'Menampilkan data terakhir yang berhasil dimuat.',
                style:
                    theme.textTheme.bodySmall?.copyWith(
                  color:
                      theme.colorScheme.onErrorContainer,
                ),
              ),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: provider.isLoading
                  ? null
                  : provider.refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboard =
        context.watch<DashboardProvider>();

    final vehicles =
        context.watch<VehicleApiProvider>();

    final profile =
        context.watch<ProfileProvider>();

    final data = dashboard.dashboard;

    final nextService = data?.nextService;

    // Memeriksa peringatan servis dari Dashboard API.
    final needsServiceAttention =
        nextService != null &&
        !dashboard.isStale &&
        !dashboard.hasError &&
        (nextService.isDueSoon ||
            nextService.isDueToday ||
            nextService.isOverdue);

    // Memperbarui data Dashboard dan modul terkait.
    Future<void> refresh() async {
      final services =
          context.read<ServiceReminderProvider>();

      await Future.wait([
        dashboard.resetFilter(),
        vehicles.loadVehicles(),
        services.loadReminders(),
        profile.loadProfile(),
      ]);
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 800,
            ),
            child: RefreshIndicator(
              onRefresh: refresh,
              child: ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  32,
                ),
                children: [
                  // Header Dashboard.
                  _buildHeader(
                    context,
                    profile,
                  ),
                  const SizedBox(height: 24),

                  // Loading awal Dashboard.
                  if (data == null &&
                      dashboard.isLoading)
                    const AppLoading(
                      message: 'Memuat Dashboard...',
                    )
                  else if (data == null)
                    _buildError(
                      context,
                      dashboard,
                    )
                  else ...[
                    if (dashboard.hasError) ...[
                      _buildError(
                        context,
                        dashboard,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Informasi pembaruan data.
                    if (dashboard.isLoading) ...[
                      const LinearProgressIndicator(),
                      const SizedBox(height: 12),
                    ],

                    if (dashboard.isStale &&
                        !dashboard.hasError) ...[
                      const Text(
                        'Ringkasan sedang diperbarui.',
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Kartu saldo dari backend.
                    DashboardBalanceCard(
                      summary: data,
                      onTap: () {
                        context.goNamed(
                          AppRoutes.reportsName,
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 28),

                  // Aksi cepat pengguna.
                  _sectionTitle(
                    context,
                    'Aksi cepat',
                  ),
                  const SizedBox(height: 12),
                  const DashboardQuickActions(),
                  const SizedBox(height: 28),

                  // Ringkasan keuangan harian.
                  if (data != null) ...[
                    _sectionTitle(
                      context,
                      'Ringkasan hari ini',
                    ),
                    const SizedBox(height: 16),
                    _buildSummaryGrid(
                      context,
                      data,
                      dashboard.isStale,
                    ),
                    const SizedBox(height: 28),
                  ],

                  // Pengingat servis yang perlu perhatian.
                  if (data != null &&
                      needsServiceAttention) ...[
                    _sectionTitle(
                      context,
                      'Pengingat Servis',
                    ),
                    const SizedBox(height: 12),
                    _buildServiceAlert(
                      context,
                      data,
                      vehicles,
                    ),
                    const SizedBox(height: 28),
                  ],

                  // Ringkasan kendaraan.
                  _sectionTitle(
                    context,
                    'Kendaraan saya',
                  ),
                  const SizedBox(height: 16),
                  _buildVehicle(
                    context,
                    vehicles,
                  ),
                  const SizedBox(height: 28),

                  // Grafik mingguan dan aktivitas terbaru.
                  if (data != null) ...[
                    _sectionTitle(
                      context,
                      'Keuangan 7 hari terakhir',
                    ),
                    const SizedBox(height: 16),
                    _buildWeeklyChart(data),
                    const SizedBox(height: 28),

                    _sectionTitle(
                      context,
                      'Aktivitas terbaru',
                    ),
                    const SizedBox(height: 16),
                    _buildActivities(
                      context,
                      data,
                    ),
                  ],

                  // Akses development tools.
                  if (AppRouter.enableDevelopmentTools) ...[
                    const SizedBox(height: 24),
                    AppCard(
                      onTap: () {
                        context.pushNamed(
                          AppRoutes.designSystemName,
                        );
                      },
                      child: const Row(
                        children: [
                          Icon(Icons.palette_outlined),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Design System Preview',
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  Text(
                    'RIDEON • Ride Smart, Earn More.',
                    textAlign: TextAlign.center,
                    style:
                        Theme.of(context).textTheme.bodySmall,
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