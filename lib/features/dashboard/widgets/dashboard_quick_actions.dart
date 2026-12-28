import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';

class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;

        final columns =
            constraints.maxWidth < 280 ? 2 : 4;

        final width =
            (constraints.maxWidth -
                    spacing * (columns - 1)) /
                columns;

        // Daftar aksi cepat Dashboard.
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: width,
              child: _QuickAction(
                label: 'Income',
                icon: Icons.add_rounded,
                color: const Color(0xFF22C55E),
                onTap: () {
                  context.goNamed(AppRoutes.incomeName);
                },
              ),
            ),
            SizedBox(
              width: width,
              child: _QuickAction(
                label: 'Expense',
                icon: Icons.remove_rounded,
                color: const Color(0xFFA78BFA),
                onTap: () {
                  context.goNamed(AppRoutes.expenseName);
                },
              ),
            ),
            SizedBox(
              width: width,
              child: _QuickAction(
                label: 'Service',
                icon: Icons.build_rounded,
                color: const Color(0xFFF59E0B),
                onTap: () {
                  context.pushNamed(
                    AppRoutes.serviceReminderName,
                  );
                },
              ),
            ),
            SizedBox(
              width: width,
              child: _QuickAction(
                label: 'Laporan',
                icon: Icons.bar_chart_rounded,
                color: const Color(0xFF14B8A6),
                onTap: () {
                  context.goNamed(AppRoutes.reportsName);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuickAction extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_QuickAction> createState() =>
      _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark =
        theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.onTap,
            onHighlightChanged: (value) {
              setState(() => _isPressed = value);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Kartu icon dengan efek gradient.
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.color.withValues(
                            alpha: isDark ? 0.30 : 0.20,
                          ),
                          widget.color.withValues(
                            alpha: 0.08,
                          ),
                        ],
                      ),
                      borderRadius:
                          BorderRadius.circular(20),
                      border: Border.all(
                        color: widget.color.withValues(
                          alpha: 0.20,
                        ),
                      ),
                    ),
                    child: Icon(
                      widget.icon,
                      color: isDark
                          ? widget.color
                          : Color.lerp(
                              widget.color,
                              Colors.black,
                              0.30,
                            ),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(
                      fontWeight: FontWeight.w700,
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