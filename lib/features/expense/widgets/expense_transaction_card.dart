import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/app_card.dart';
import '../models/expense_model.dart';

class ExpenseTransactionCard extends StatelessWidget {
  final ExpenseModel expense;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ExpenseTransactionCard({
    super.key,
    required this.expense,
    this.onEdit,
    this.onDelete,
  });

  // Format nominal rupiah.
  static String currency(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(amount);
  }

  // Icon berdasarkan kategori pengeluaran.
  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Bensin':
        return Icons.local_gas_station_rounded;

      case 'Makan':
        return Icons.restaurant_rounded;

      case 'Parkir':
        return Icons.local_parking_rounded;

      case 'Service':
        return Icons.build_rounded;

      case 'Pulsa & Internet':
        return Icons.wifi_rounded;

      case 'Cuci Motor':
        return Icons.water_drop_rounded;

      case 'Cicilan Motor':
        return Icons.two_wheeler_rounded;

      default:
        return Icons.receipt_long_rounded;
    }
  }

  // Warna berdasarkan kategori pengeluaran.
  static Color categoryColor(String category) {
    switch (category) {
      case 'Bensin':
        return const Color(0xFFF59E0B);

      case 'Makan':
        return const Color(0xFFA78BFA);

      case 'Parkir':
        return const Color(0xFF14B8A6);

      case 'Service':
        return const Color(0xFF3B82F6);

      case 'Pulsa & Internet':
        return const Color(0xFF6366F1);

      case 'Cuci Motor':
        return const Color(0xFF06B6D4);

      case 'Cicilan Motor':
        return const Color(0xFFF43F5E);

      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final color = categoryColor(expense.category);

    final expenseColor = isDark
        ? const Color(0xFFC4B5FD)
        : const Color(0xFF7C3AED);

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon kategori pengeluaran.
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              categoryIcon(expense.category),
              color: isDark
                  ? color
                  : Color.lerp(
                      color,
                      Colors.black,
                      0.25,
                    ),
              size: 25,
            ),
          ),
          const SizedBox(width: 12),

          // Informasi transaksi.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        expense.category,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),

                    // Menu transaksi.
                    if (onEdit != null || onDelete != null)
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        tooltip: 'Opsi transaksi',
                        icon: const Icon(
                          Icons.more_vert_rounded,
                          size: 20,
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
                                  Icon(Icons.edit_outlined),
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
                const SizedBox(height: 4),

                // Tanggal transaksi.
                Text(
                  DateFormat('dd/MM/yyyy')
                      .format(expense.date),
                  style: theme.textTheme.bodySmall,
                ),

                if (expense.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    expense.notes,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],

                const SizedBox(height: 12),

                // Nominal pengeluaran.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: expenseColor.withValues(
                      alpha: 0.10,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '-${currency(expense.amount)}',
                    style: TextStyle(
                      color: expenseColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}