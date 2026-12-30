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

  // Menampilkan nominal dengan presisi desimal.
  static String currency(num amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    ).format(amount);
  }

  // Menentukan identitas kategori untuk tampilan.
  static String _categoryKey(
    String category, {
    String? slug,
  }) {
    if (slug != null && slug.isNotEmpty) {
      return slug.toLowerCase();
    }

    // Kompatibilitas nama kategori sebelumnya.
    return switch (category.toLowerCase().trim()) {
      'bensin' => 'fuel',
      'makan' => 'food',
      'parkir' => 'parking',
      'service' || 'servis' => 'maintenance',
      'internet' || 'pulsa & internet' => 'internet',
      'cuci motor' => 'wash',
      'cicilan motor' => 'installment',
      _ => 'other',
    };
  }

  // Menentukan icon berdasarkan slug kategori.
  static IconData categoryIcon(
    String category, {
    String? slug,
  }) {
    final key = _categoryKey(
      category,
      slug: slug,
    );

    switch (key) {
      case 'fuel':
        return Icons.local_gas_station_rounded;

      case 'food':
        return Icons.restaurant_rounded;

      case 'parking':
        return Icons.local_parking_rounded;

      case 'maintenance':
        return Icons.build_rounded;

      case 'internet':
        return Icons.wifi_rounded;

      case 'wash':
        return Icons.water_drop_rounded;

      case 'installment':
        return Icons.two_wheeler_rounded;

      default:
        return Icons.receipt_long_rounded;
    }
  }

  // Menentukan warna kategori.
  static Color categoryColor(
    String category, {
    String? slug,
  }) {
    final key = _categoryKey(
      category,
      slug: slug,
    );

    switch (key) {
      case 'fuel':
        return const Color(0xFFF59E0B);

      case 'food':
        return const Color(0xFFA78BFA);

      case 'parking':
        return const Color(0xFF14B8A6);

      case 'maintenance':
        return const Color(0xFF3B82F6);

      case 'internet':
        return const Color(0xFF6366F1);

      case 'wash':
        return const Color(0xFF06B6D4);

      case 'installment':
        return const Color(0xFFF43F5E);

      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark =
        theme.brightness == Brightness.dark;

    final color = categoryColor(
      expense.category,
      slug: expense.categorySlug,
    );

    final expenseColor = isDark
        ? const Color(0xFFC4B5FD)
        : const Color(0xFF7C3AED);

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(22),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // Icon kategori pengeluaran.
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: 0.15,
              ),
              borderRadius:
                  BorderRadius.circular(17),
            ),
            child: Icon(
              categoryIcon(
                expense.category,
                slug: expense.categorySlug,
              ),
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
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        expense.category,
                        style: theme
                            .textTheme.titleMedium
                            ?.copyWith(
                              fontWeight:
                                  FontWeight.w800,
                            ),
                      ),
                    ),

                    // Menu edit dan hapus.
                    if (onEdit != null ||
                        onDelete != null)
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
                const SizedBox(height: 4),

                // Tanggal transaksi.
                Text(
                  DateFormat('dd/MM/yyyy').format(
                    expense.date,
                  ),
                  style: theme.textTheme.bodySmall,
                ),

                // Catatan transaksi.
                if (expense.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    expense.notes,
                    maxLines: 3,
                    overflow:
                        TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],

                const SizedBox(height: 12),

                // Nominal pengeluaran dari backend.
                Container(
                  padding:
                      const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                  decoration: BoxDecoration(
                    color: expenseColor.withValues(
                      alpha: 0.10,
                    ),
                    borderRadius:
                        BorderRadius.circular(10),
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