import 'package:flutter/material.dart';

import '../../../core/utils/money.dart';
import '../../../core/utils/money_formatter.dart';

import '../dto/dashboard_dto.dart';

/// Kartu saldo Dashboard dari data backend.
class DashboardBalanceCard extends StatelessWidget {
  final DashboardDto summary;
  final VoidCallback? onTap;

  const DashboardBalanceCard({
    super.key,
    required this.summary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isProfit =
        !summary.netIncome.isNegative;

    // Menentukan warna berdasarkan pendapatan bersih.
    final gradientColors = isProfit
        ? const [
            Color(0xFF14532D),
            Color(0xFF166534),
            Color(0xFF15803D),
          ]
        : const [
            Color(0xFF7F1D1D),
            Color(0xFF991B1B),
          ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(
              alpha: 0.20,
            ),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius:
            BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // Ornamen dekoratif kartu saldo.
                Positioned(
                  right: -55,
                  top: -65,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(
                        alpha: 0.05,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: -15,
                  bottom: -80,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(
                        alpha: 0.04,
                      ),
                    ),
                  ),
                ),

                // Informasi saldo utama.
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'PENDAPATAN BERSIH HARI INI',
                              style: TextStyle(
                                color: Colors.white
                                    .withValues(alpha: 0.75),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_outlined,
                              color: Colors.white,
                              size: 25,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Pendapatan bersih dari response backend.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          MoneyFormatter.currency(
                            summary.netIncome,
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            color: Colors.white70,
                            size: 14,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ringkasan keuangan hari ini',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Divider(
                        color: Colors.white24,
                      ),
                      const SizedBox(height: 16),

                      // Total pemasukan dan pengeluaran.
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final income = _BalanceItem(
                            label: 'Pemasukan',
                            amount: summary.totalIncome,
                            icon:
                                Icons.south_west_rounded,
                            color:
                                const Color(0xFF86EFAC),
                          );

                          final expense = _BalanceItem(
                            label: 'Pengeluaran',
                            amount: summary.totalExpense,
                            icon:
                                Icons.north_east_rounded,
                            color:
                                const Color(0xFFDDD6FE),
                          );

                          if (constraints.maxWidth < 260) {
                            return Column(
                              children: [
                                income,
                                const SizedBox(height: 16),
                                expense,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: income),
                              const SizedBox(width: 12),
                              Expanded(child: expense),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Item informasi pemasukan atau pengeluaran.
class _BalanceItem extends StatelessWidget {
  final String label;
  final Money amount;
  final IconData icon;
  final Color color;

  const _BalanceItem({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(
              alpha: 0.12,
            ),
          ),
          child: Icon(
            icon,
            color: color,
            size: 18,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  MoneyFormatter.currency(amount),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}