import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/app_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  // Membuat pilihan tema aplikasi.
  Widget _themeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode mode,
    required ThemeProvider provider,
  }) {
    final theme = Theme.of(context);
    final selected = provider.themeMode == mode;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 8,
      ),
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary
              .withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: theme.colorScheme.primary,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(
        selected
            ? Icons.check_circle_rounded
            : Icons.radio_button_unchecked_rounded,
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.outline,
      ),
      selected: selected,
      onTap: () {
        provider.setThemeMode(mode);
      },
    );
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

  Widget _infoItem({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(subtitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ThemeProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 800,
            ),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Personalisasi pengalamanmu.',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sesuaikan tampilan RIDEON '
                  'dengan preferensimu.',
                ),
                const SizedBox(height: 28),
                _sectionTitle(
                  context,
                  'Tampilan aplikasi',
                ),
                const SizedBox(height: 16),

                // Pengaturan tema.
                AppCard(
                  child: Column(
                    children: [
                      _themeOption(
                        context,
                        title: 'Light Mode',
                        subtitle: 'Tampilan terang dan bersih',
                        icon: Icons.light_mode_outlined,
                        mode: ThemeMode.light,
                        provider: provider,
                      ),
                      const Divider(),
                      _themeOption(
                        context,
                        title: 'Dark Mode',
                        subtitle: 'Nyaman digunakan malam hari',
                        icon: Icons.dark_mode_outlined,
                        mode: ThemeMode.dark,
                        provider: provider,
                      ),
                      const Divider(),
                      _themeOption(
                        context,
                        title: 'System Mode',
                        subtitle: 'Ikuti pengaturan perangkat',
                        icon: Icons.smartphone_rounded,
                        mode: ThemeMode.system,
                        provider: provider,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _sectionTitle(
                  context,
                  'Informasi aplikasi',
                ),
                const SizedBox(height: 16),

                // Informasi status aplikasi.
                AppCard(
                  child: Column(
                    children: [
                      _infoItem(
                        title: 'Versi aplikasi',
                        subtitle: 'Development',
                        icon: Icons.info_outline_rounded,
                      ),
                      const Divider(),
                      _infoItem(
                        title: 'Penyimpanan data',
                        subtitle: 'Local Storage',
                        icon: Icons.storage_rounded,
                      ),
                      const Divider(),
                      _infoItem(
                        title: 'Bahasa',
                        subtitle: 'Bahasa Indonesia',
                        icon: Icons.language_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Branding RIDEON.
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF14532D),
                        Color(0xFF166534),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.two_wheeler_rounded,
                        color: Color(0xFF86EFAC),
                        size: 58,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'RIDEON',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Ride Smart, Earn More.',
                        style: TextStyle(
                          color: Color(0xFFBBF7D0),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Teman perjalanan dan '
                        'pengelolaan keuangan driver.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                        ),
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
