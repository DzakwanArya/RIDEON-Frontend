import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainNavigation extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigation({
    super.key,
    required this.navigationShell,
  });

  // Berpindah halaman tanpa menghilangkan state.
  void _changeTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation:
          index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: navigationShell,

      // Floating bottom navigation.
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          12,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: theme.colorScheme.outlineVariant
                  .withValues(alpha: 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: isDark ? 0.22 : 0.07,
                ),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavigationItem(
                label: 'Home',
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                isSelected:
                    navigationShell.currentIndex == 0,
                onTap: () => _changeTab(0),
              ),
              _NavigationItem(
                label: 'Income',
                icon: Icons.account_balance_wallet_outlined,
                activeIcon: Icons.account_balance_wallet_rounded,
                isSelected:
                    navigationShell.currentIndex == 1,
                onTap: () => _changeTab(1),
              ),
              _NavigationItem(
                label: 'Expense',
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long_rounded,
                isSelected:
                    navigationShell.currentIndex == 2,
                onTap: () => _changeTab(2),
              ),
              _NavigationItem(
                label: 'Laporan',
                icon: Icons.bar_chart_outlined,
                activeIcon: Icons.bar_chart_rounded,
                isSelected:
                    navigationShell.currentIndex == 3,
                onTap: () => _changeTab(3),
              ),
              _NavigationItem(
                label: 'Profil',
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                isSelected:
                    navigationShell.currentIndex == 4,
                onTap: () => _changeTab(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final activeColor = isDark
        ? const Color(0xFF86EFAC)
        : const Color(0xFF15803D);

    final inactiveColor =
        theme.colorScheme.onSurfaceVariant;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 4,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animasi indikator menu aktif.
                  AnimatedContainer(
                    duration: const Duration(
                      milliseconds: 250,
                    ),
                    curve: Curves.easeOutCubic,
                    width: isSelected ? 48 : 40,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF22C55E)
                          : Colors.transparent,
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                    child: AnimatedScale(
                      scale: isSelected ? 1.08 : 1,
                      duration: const Duration(
                        milliseconds: 200,
                      ),
                      child: Icon(
                        isSelected ? activeIcon : icon,
                        size: 23,
                        color: isSelected
                            ? const Color(0xFF052E16)
                            : inactiveColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),

                  // Label navigasi.
                  AnimatedDefaultTextStyle(
                    duration: const Duration(
                      milliseconds: 200,
                    ),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: isSelected
                          ? activeColor
                          : inactiveColor,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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