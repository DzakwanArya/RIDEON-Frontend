import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../expense/providers/expense_provider.dart';
import '../../income/providers/income_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../vehicle/providers/vehicle_provider.dart';
import '../models/dashboard_summary.dart';
import '../widgets/dashboard_balance_card.dart';
import '../widgets/dashboard_quick_actions.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String _currency(int value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);
  }

  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';

    return 'Selamat malam';
  }

  Widget _sectionTitle(
    BuildContext context,
    String title,
  ) {
    return Text(
      title,
      style: Theme.of(context)
          .textTheme
          .titleLarge
          ?.copyWith(fontWeight: FontWeight.w800),
    );
  }

  // Header dengan informasi profil pengguna.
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${_greeting()}, 👋'),
              const SizedBox(height: 4),
              Text(
                !provider.hasLoaded ||
                        profile.name == 'Driver RIDEON'
                    ? 'Sobat RIDEON'
                    : profile.firstName,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                DateFormat('dd/MM/yyyy')
                    .format(DateTime.now()),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () {
            context.goNamed(AppRoutes.profileName);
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

  // Ringkasan keuangan dan jadwal service.
  Widget _buildSummaryGrid(
    BuildContext context,
    IncomeProvider income,
    ExpenseProvider expense,
    VehicleProvider vehicles,
  ) {
    final vehicle = vehicles.primaryVehicle;

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;

        final columns =
            constraints.maxWidth >= 320 ? 2 : 1;

        final width =
            (constraints.maxWidth - spacing * (columns - 1)) /
                columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            BentoCard(
              width: width,
              title: 'Pendapatan',
              value: _currency(income.todayIncome),
              subtitle: 'Penghasilan order',
              icon: Icons.trending_up_rounded,
              variant: BentoCardVariant.income,
              valueFontSize: 20,
              onTap: () {
                context.goNamed(AppRoutes.incomeName);
              },
            ),
            BentoCard(
              width: width,
              title: 'Pengeluaran',
              value: _currency(expense.todayExpense),
              subtitle: 'Biaya operasional',
              icon: Icons.trending_down_rounded,
              variant: BentoCardVariant.expense,
              valueFontSize: 20,
              onTap: () {
                context.goNamed(AppRoutes.expenseName);
              },
            ),
            BentoCard(
              width: width,
              title: 'Tip Customer',
              value: _currency(income.todayTips),
              subtitle: 'Penghasilan tambahan',
              icon: Icons.volunteer_activism_outlined,
              variant: BentoCardVariant.tip,
              valueFontSize: 20,
              onTap: () {
                context.goNamed(AppRoutes.incomeName);
              },
            ),
            BentoCard(
              width: width,
              title: 'Service Motor',
              value: !vehicles.hasLoaded
                  ? 'Belum tersedia'
                  : vehicle?.countdownLabel ??
                      'Belum diatur',
              subtitle: vehicle?.statusLabel ??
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

  // Kartu kendaraan utama.
  Widget _buildVehicle(
    BuildContext context,
    VehicleProvider provider,
  ) {
    final vehicle = provider.primaryVehicle;
    final theme = Theme.of(context);

    return AppCard(
      onTap: () {
        context.pushNamed(AppRoutes.vehicleName);
      },
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFBBF7D0),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.two_wheeler_rounded,
              size: 32,
              color: Color(0xFF14532D),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  !provider.hasLoaded
                      ? 'Kendaraan belum tersedia'
                      : vehicle?.name ??
                          'Tambah kendaraan',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  vehicle == null
                      ? 'Kelola motor operasionalmu'
                      : '${vehicle.plateNumber} • '
                          '${vehicle.year}',
                  style: theme.textTheme.bodySmall,
                ),
                if (vehicle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Service: '
                    '${DateFormat('dd/MM/yyyy').format(vehicle.nextServiceDate)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  // Menggabungkan aktivitas income dan expense.
  Widget _buildActivities(
    BuildContext context,
    IncomeProvider income,
    ExpenseProvider expense,
  ) {
    final theme = Theme.of(context);

    final activities = <_Activity>[
      ...income.transactions.map(
        (item) => _Activity(
          title: item.platform,
          amount: item.total,
          date: item.date,
          isIncome: true,
        ),
      ),
      ...expense.transactions.map(
        (item) => _Activity(
          title: item.category,
          amount: item.amount,
          date: item.date,
          isIncome: false,
        ),
      ),
    ];

    activities.sort(
      (a, b) => b.date.compareTo(a.date),
    );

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
                context.goNamed(AppRoutes.incomeName);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Catat Pendapatan'),
            ),
          ],
        ),
      );
    }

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
          padding: const EdgeInsets.only(bottom: 12),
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
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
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
                        item.title,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd/MM/yyyy')
                            .format(item.date),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.isIncome ? '+' : '-'}'
                        '${_currency(item.amount)}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final income = context.watch<IncomeProvider>();
    final expense = context.watch<ExpenseProvider>();
    final vehicles = context.watch<VehicleProvider>();
    final profile = context.watch<ProfileProvider>();

    final hasLoaded =
        income.hasLoaded && expense.hasLoaded;

    final isLoading =
        income.isLoading || expense.isLoading;

    final vehicle = vehicles.primaryVehicle;

    final summary = DashboardSummary(
      income: income.todayIncome,
      expense: expense.todayExpense,
      tips: income.todayTips,
      vehicleName: vehicle?.name,
      nextServiceDate: vehicle?.nextServiceDate,
    );

    // Memperbarui seluruh data Dashboard.
    Future<void> refresh() async {
      await Future.wait([
        income.loadTransactions(),
        expense.loadTransactions(),
        vehicles.loadVehicles(),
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
                  20, 24, 20, 32,
                ),
                children: [
                  _buildHeader(context, profile),
                  const SizedBox(height: 24),

                  if (!hasLoaded && isLoading)
                    const AppLoading(
                      message: 'Memuat ringkasan...',
                    )
                  else if (!hasLoaded)
                    AppCard(
                      child: Column(
                        children: [
                          const Text(
                            'Ringkasan belum tersedia.',
                          ),
                          TextButton(
                            onPressed: refresh,
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    if (income.error != null ||
                        expense.error != null) ...[
                      const Text(
                        'Sebagian data gagal diperbarui.',
                      ),
                      const SizedBox(height: 12),
                    ],
                    DashboardBalanceCard(
                      summary: summary,
                      onTap: () {
                        context.goNamed(
                          AppRoutes.reportsName,
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 28),
                  _sectionTitle(context, 'Aksi cepat'),
                  const SizedBox(height: 12),
                  const DashboardQuickActions(),
                  const SizedBox(height: 28),

                  if (hasLoaded) ...[
                    _sectionTitle(
                      context,
                      'Ringkasan hari ini',
                    ),
                    const SizedBox(height: 16),
                    _buildSummaryGrid(
                      context,
                      income,
                      expense,
                      vehicles,
                    ),
                    const SizedBox(height: 28),
                  ],

                  _sectionTitle(
                    context,
                    'Kendaraan utama',
                  ),
                  const SizedBox(height: 16),
                  _buildVehicle(context, vehicles),
                  const SizedBox(height: 28),

                  if (hasLoaded) ...[
                    _sectionTitle(
                      context,
                      'Aktivitas terbaru',
                    ),
                    const SizedBox(height: 16),
                    _buildActivities(
                      context,
                      income,
                      expense,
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
                          Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                  Text(
                    'RIDEON • Ride Smart, Earn More.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall,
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

// Model aktivitas Dashboard.
class _Activity {
  final String title;
  final int amount;
  final DateTime date;
  final bool isIncome;

  const _Activity({
    required this.title,
    required this.amount,
    required this.date,
    required this.isIncome,
  });
}