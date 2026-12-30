import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error_state.dart';
import '../../../shared/widgets/app_loading.dart';

import '../../auth/providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // Membuka halaman edit profil.
  Future<void> _openEditProfile(
    BuildContext context,
    ProfileProvider provider,
  ) async {
    final success = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditProfilePage(provider: provider)),
    );

    if (!context.mounted || success != true) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui.')),
      );
  }

  // Menampilkan informasi aplikasi.
  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      useRootNavigator: false,
      applicationName: 'RIDEON',
      applicationVersion: '1.0.0',
      applicationIcon: const CircleAvatar(
        radius: 28,
        backgroundColor: Color(0xFFBBF7D0),
        child: Icon(
          Icons.two_wheeler_rounded,
          color: Color(0xFF14532D),
          size: 30,
        ),
      ),
      children: const [
        Text('Ride Smart, Earn More.'),
        SizedBox(height: 12),
        Text(
          'RIDEON membantu driver mengelola '
          'pendapatan, pengeluaran, laporan keuangan, '
          'dan jadwal perawatan kendaraan.',
        ),
      ],
    );
  }

  // Menjalankan logout melalui backend.
  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthProvider>();

    if (auth.isLoading) return;

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.logout_rounded),
          title: const Text('Keluar dari RIDEON?'),
          content: const Text(
            'Kamu perlu masuk kembali untuk '
            'menggunakan akun RIDEON.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    if (auth.isLoading || !auth.isAuthenticated) {
      return;
    }

    final success = await auth.logout();

    if (!context.mounted) return;

    // Router menangani navigasi setelah logout.
    if (success || !auth.isAuthenticated) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(auth.error ?? 'Gagal keluar dari akun.')),
    );
  }

  // Membuat judul kelompok menu.
  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w800),
    );
  }

  // Membuat item menu profil.
  Widget _menuItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: theme.colorScheme.primary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }

  // Membuat kartu profil pengguna.
  Widget _profileCard(BuildContext context, ProfileProvider provider) {
    final theme = Theme.of(context);
    final profile = provider.profile;

    return AppCard(
      child: Column(
        children: [
          // Avatar akun.
          CircleAvatar(
            radius: 44,
            backgroundColor: const Color(0xFFBBF7D0),
            child: Text(
              profile.initials,
              style: const TextStyle(
                color: Color(0xFF14532D),
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Nama pengguna dari backend.
          Text(
            profile.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          // Email pengguna dari backend.
          Text(
            profile.email,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),

          const SizedBox(height: 12),

          const Chip(
            avatar: Icon(Icons.two_wheeler_rounded, size: 18),
            label: Text('Driver RIDEON'),
          ),

          const SizedBox(height: 16),

          // Tombol edit profil.
          AppButton(
            label: 'Edit Profil',
            icon: Icons.edit_outlined,
            variant: AppButtonVariant.outlined,
            isDisabled: !provider.canEdit,
            onPressed: () {
              _openEditProfile(context, provider);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<ProfileProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: RefreshIndicator(
              onRefresh: provider.loadProfile,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                children: [
                  // Header halaman profil.
                  Text(
                    'Profil Saya',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Kelola informasi akunmu.',
                    style: theme.textTheme.bodySmall,
                  ),

                  const SizedBox(height: 24),

                  // Menampilkan status pemuatan profil.
                  if (!provider.hasLoaded && provider.isLoading)
                    const AppLoading(message: 'Memuat profil...')
                  else if (!provider.hasLoaded)
                    AppErrorState(
                      title: 'Gagal memuat profil',
                      description:
                          provider.error ?? 'Silakan muat ulang profil.',
                      onRetry: provider.loadProfile,
                    )
                  else
                    _profileCard(context, provider),

                  if (provider.hasLoaded && provider.hasError) ...[
                    const SizedBox(height: 12),
                    AppErrorState(
                      title: 'Gagal menyegarkan profil',
                      description: provider.error ?? 'Silakan coba kembali.',
                      onRetry: provider.loadProfile,
                    ),
                  ],

                  const SizedBox(height: 28),

                  _sectionTitle(context, 'Kendaraan & aktivitas'),

                  const SizedBox(height: 16),

                  // Menu kendaraan dan aktivitas.
                  AppCard(
                    child: Column(
                      children: [
                        _menuItem(
                          context,
                          title: 'Kendaraan Saya',
                          subtitle: 'Kelola motor operasional',
                          icon: Icons.two_wheeler_rounded,
                          onTap: () {
                            context.pushNamed(AppRoutes.vehicleName);
                          },
                        ),

                        const Divider(),

                        _menuItem(
                          context,
                          title: 'Service Reminder',
                          subtitle: 'Atur jadwal perawatan',
                          icon: Icons.build_outlined,
                          onTap: () {
                            context.pushNamed(AppRoutes.serviceReminderName);
                          },
                        ),

                        const Divider(),

                        _menuItem(
                          context,
                          title: 'Laporan Keuangan',
                          subtitle: 'Pantau penghasilanmu',
                          icon: Icons.bar_chart_rounded,
                          onTap: () {
                            context.goNamed(AppRoutes.reportsName);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  _sectionTitle(context, 'Akun & aplikasi'),

                  const SizedBox(height: 16),

                  // Menu pengaturan akun.
                  AppCard(
                    child: Column(
                      children: [
                        _menuItem(
                          context,
                          title: 'Pengaturan',
                          subtitle: 'Personalisasi aplikasi',
                          icon: Icons.settings_outlined,
                          onTap: () {
                            context.pushNamed(AppRoutes.settingsName);
                          },
                        ),

                        const Divider(),

                        _menuItem(
                          context,
                          title: 'Tentang RIDEON',
                          subtitle: 'Informasi aplikasi',
                          icon: Icons.info_outline_rounded,
                          onTap: () {
                            _showAbout(context);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Tombol keluar dari akun.
                  AppButton(
                    label: 'Keluar',
                    loadingLabel: 'Mengakhiri sesi...',
                    icon: Icons.logout_rounded,
                    variant: AppButtonVariant.danger,
                    isLoading: auth.isLoading,
                    isDisabled: !auth.isAuthenticated || provider.isSaving,
                    onPressed: auth.isLoading || provider.isSaving
                        ? null
                        : () => _logout(context),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'RIDEON • Ride Smart, Earn More.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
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
