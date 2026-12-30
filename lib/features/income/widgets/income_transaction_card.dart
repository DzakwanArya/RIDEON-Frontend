import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_card.dart';

import '../models/income_model.dart';

class IncomeTransactionCard extends StatelessWidget {
  final IncomeModel income;

  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const IncomeTransactionCard({
    super.key,
    required this.income,
    this.onEdit,
    this.onDelete,
  });

  // Menampilkan nominal rupiah.
  static String currency(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    ).format(amount);
  }

  // Menentukan warna berdasarkan platform.
  static Color platformColor(String platform) {
    final name = platform.toLowerCase();

    if (name.startsWith('go')) {
      return const Color(0xFF22C55E);
    }

    if (name.startsWith('grab')) {
      return const Color(0xFF10B981);
    }

    if (name.startsWith('shopee')) {
      return const Color(0xFFF97316);
    }

    if (name.startsWith('maxim')) {
      return const Color(0xFFEAB308);
    }

    return const Color(0xFF6366F1);
  }

  // Menentukan icon platform.
  static IconData platformIcon(String platform) {
    if (platform.toLowerCase().contains('food')) {
      return Icons.restaurant_rounded;
    }

    return Icons.two_wheeler_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark =
        theme.brightness == Brightness.dark;

    final color = platformColor(
      income.platform,
    );

    final incomeColor = isDark
        ? const Color(0xFF86EFAC)
        : const Color(0xFF15803D);

    return AppCard(
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(24),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // Informasi platform dan tanggal.
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(
                    alpha: 0.15,
                  ),
                  borderRadius:
                      BorderRadius.circular(17),
                ),
                child: Icon(
                  platformIcon(
                    income.platform,
                  ),
                  color: isDark
                      ? color
                      : Color.lerp(
                          color,
                          Colors.black,
                          0.25,
                        ),
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      income.platform,
                      style:
                          theme.textTheme.titleMedium
                              ?.copyWith(
                                fontWeight:
                                    FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 5),

                    Text(
                      DateFormat(
                        'dd/MM/yyyy',
                      ).format(income.date),
                      style:
                          theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              // Menu edit dan hapus transaksi.
              if (onEdit != null ||
                  onDelete != null)
                PopupMenuButton<String>(
                  tooltip: 'Opsi transaksi',
                  icon: const Icon(
                    Icons.more_vert_rounded,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit?.call();
                    } else if (value == 'delete') {
                      onDelete?.call();
                    }
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                            ),
                            SizedBox(width: 12),
                            Text('Edit'),
                          ],
                        ),
                      ),

                    if (onDelete != null)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Hapus',
                              style: TextStyle(
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),

          const Divider(),
          const SizedBox(height: 12),

          // Rincian pendapatan order dan tip.
          Row(
            children: [
              Expanded(
                child: _IncomeDetail(
                  label: 'Pendapatan order',
                  amount:
                      currency(income.amount),
                  color:
                      theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: _IncomeDetail(
                  label: 'Tip customer',
                  amount:
                      '+${currency(income.tip)}',
                  color: incomeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Total pendapatan dari backend.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: incomeColor.withValues(
                alpha: 0.10,
              ),
              borderRadius:
                  BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total pendapatan',
                    style: TextStyle(
                      color: incomeColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      currency(income.total),
                      style: TextStyle(
                        color: incomeColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Menampilkan catatan transaksi.
          if (income.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 14),

            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notes_rounded,
                  size: 17,
                  color: theme
                      .colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    income.notes,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _IncomeDetail extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;

  const _IncomeDetail({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 6),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}