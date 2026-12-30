import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/theme_provider.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';

import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../profile/pages/change_password_page.dart';
import '../../service_reminder/providers/service_reminder_provider.dart';

import '../providers/notification_settings_provider.dart';
import '../repositories/notification_settings_repository.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isAuthenticated) {
      return const SizedBox.shrink();
    }

    // Menyediakan pengaturan untuk pengguna aktif.
    return ChangeNotifierProvider<NotificationSettingsProvider>(
      key: ValueKey(auth.userId),
      create: (context) {
        return NotificationSettingsProvider(
          repository: NotificationSettingsRepository(
            apiClient: context.read<ApiClient>(),
          ),
          authProvider: context.read<AuthProvider>(),
        )..loadSettings();
      },
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  // Membuat judul kelompok pengaturan.
  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w800),
    );
  }

  // Membuat ikon menu pengaturan.
  Widget _menuIcon(BuildContext context, IconData icon) {
    final theme = Theme.of(context);

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: theme.colorScheme.primary),
    );
  }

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
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      leading: _menuIcon(context, icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: Icon(
        selected
            ? Icons.check_circle_rounded
            : Icons.radio_button_unchecked_rounded,
        color: selected ? theme.colorScheme.primary : theme.colorScheme.outline,
      ),
      selected: selected,
      onTap: () {
        provider.setThemeMode(mode);
      },
    );
  }

  // Membuat informasi aplikasi.
  Widget _infoItem({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
    );
  }

  // Membuka pengaturan keamanan akun.
  void _openChangePassword(BuildContext context) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const ChangePasswordPage()));
  }

  // Menyimpan preferensi notifikasi.
  Future<void> _saveNotifications(
    BuildContext context,
    NotificationSettingsProvider provider,
  ) async {
    if (!provider.canSave) return;

    final success = await provider.saveSettings();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Pengaturan notifikasi berhasil disimpan.'
                : provider.error ?? 'Gagal menyimpan pengaturan.',
          ),
        ),
      );

    if (success) {
      // Menyegarkan status pengingat dari backend.
      final serviceProvider = context.read<ServiceReminderProvider>();

      final dashboardProvider = context.read<DashboardProvider>();

      await serviceProvider.loadReminders();

      if (!context.mounted) return;

      await dashboardProvider.loadDashboard();
    }
  }

  // Membuat pengaturan notifikasi.
  Widget _notificationCard(
    BuildContext context,
    NotificationSettingsProvider provider,
  ) {
    final theme = Theme.of(context);
    final draft = provider.draft;

    if (provider.isLoading && draft == null) {
      return const AppCard(child: AppLoading(message: 'Memuat pengaturan...'));
    }

    if (draft == null) {
      return AppErrorState(
        title: 'Gagal memuat pengaturan',
        description: provider.error ?? 'Silakan muat ulang pengaturan.',
        onRetry: provider.loadSettings,
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Status aktif pengingat servis.
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              draft.serviceReminderEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              color: theme.colorScheme.primary,
            ),
            title: const Text(
              'Pengingat servis',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              draft.serviceReminderEnabled
                  ? 'Pengingat servis aktif'
                  : 'Pengingat servis dinonaktifkan',
            ),
            value: draft.serviceReminderEnabled,
            onChanged: provider.canEdit
                ? provider.setServiceReminderEnabled
                : null,
          ),

          const Divider(),

          const SizedBox(height: 12),

          // Pengaturan interval pengingat.
          Text(
            'Waktu pengingat',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  color: theme.colorScheme.primary,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    draft.reminderLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Slider pengingat 0–30 hari.
          Slider(
            value: draft.remindBeforeDays.toDouble(),
            min: 0,
            max: 30,
            divisions: 30,
            label: '${draft.remindBeforeDays} hari',
            semanticFormatterCallback: (value) {
              final days = value.round();

              return days == 0
                  ? 'Pada hari servis'
                  : '$days hari sebelum servis';
            },
            onChanged: provider.canEdit && draft.serviceReminderEnabled
                ? (value) {
                    provider.setRemindBeforeDays(value.round());
                  }
                : null,
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0 hari', style: theme.textTheme.bodySmall),
              Text('30 hari', style: theme.textTheme.bodySmall),
            ],
          ),

          const SizedBox(height: 16),

          // Informasi fungsi pengingat.
          Text(
            'Tentukan kapan jadwal servis perlu '
            'ditandai sebagai pengingat.',
            style: theme.textTheme.bodySmall,
          ),

          if (provider.hasError) ...[
            const SizedBox(height: 12),
            Text(
              provider.error ?? 'Terjadi kesalahan.',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],

          const SizedBox(height: 20),

          // Menyimpan perubahan pengaturan.
          AppButton(
            label: 'Simpan Pengaturan',
            icon: Icons.save_outlined,
            isLoading: provider.isSaving,
            loadingLabel: 'Menyimpan...',
            isDisabled: !provider.canSave,
            onPressed: () {
              _saveNotifications(context, provider);
            },
          ),

          if (provider.hasChanges && !provider.isSaving) ...[
            const SizedBox(height: 8),

            AppButton(
              label: 'Batalkan Perubahan',
              variant: AppButtonVariant.text,
              isDisabled: !provider.canEdit,
              onPressed: provider.resetChanges,
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final notificationProvider = context.watch<NotificationSettingsProvider>();

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Header halaman pengaturan.
                Text(
                  'Personalisasi pengalamanmu.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Kelola keamanan akun, pengingat, '
                  'dan tampilan RIDEON.',
                ),

                const SizedBox(height: 28),

                _sectionTitle(context, 'Keamanan akun'),

                const SizedBox(height: 16),

                // Menu perubahan password.
                AppCard(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    leading: _menuIcon(context, Icons.lock_outline_rounded),
                    title: const Text(
                      'Ubah Password',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text('Lindungi keamanan akunmu'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: notificationProvider.isSaving
                        ? null
                        : () => _openChangePassword(context),
                  ),
                ),

                const SizedBox(height: 28),

                _sectionTitle(context, 'Notifikasi & pengingat'),

                const SizedBox(height: 16),

                // Pengaturan notifikasi backend.
                _notificationCard(context, notificationProvider),

                const SizedBox(height: 28),

                _sectionTitle(context, 'Tampilan aplikasi'),

                const SizedBox(height: 16),

                // Pilihan tema aplikasi.
                AppCard(
                  child: Column(
                    children: [
                      _themeOption(
                        context,
                        title: 'Light Mode',
                        subtitle: 'Tampilan terang dan bersih',
                        icon: Icons.light_mode_outlined,
                        mode: ThemeMode.light,
                        provider: themeProvider,
                      ),

                      const Divider(),

                      _themeOption(
                        context,
                        title: 'Dark Mode',
                        subtitle: 'Nyaman digunakan malam hari',
                        icon: Icons.dark_mode_outlined,
                        mode: ThemeMode.dark,
                        provider: themeProvider,
                      ),

                      const Divider(),

                      _themeOption(
                        context,
                        title: 'System Mode',
                        subtitle: 'Ikuti pengaturan perangkat',
                        icon: Icons.smartphone_rounded,
                        mode: ThemeMode.system,
                        provider: themeProvider,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                _sectionTitle(context, 'Informasi aplikasi'),

                const SizedBox(height: 16),

                // Informasi versi dan penyimpanan.
                AppCard(
                  child: Column(
                    children: [
                      _infoItem(
                        title: 'Versi aplikasi',
                        subtitle: '1.0.0',
                        icon: Icons.info_outline_rounded,
                      ),

                      const Divider(),

                      _infoItem(
                        title: 'Penyimpanan data akun',
                        subtitle: 'Server RIDEON',
                        icon: Icons.cloud_outlined,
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
                      colors: [Color(0xFF14532D), Color(0xFF166534)],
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
                        style: TextStyle(color: Color(0xFFBBF7D0)),
                      ),

                      SizedBox(height: 16),

                      Text(
                        'Teman perjalanan dan '
                        'pengelolaan keuangan driver.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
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
