import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: theme.primaryColor,
        elevation: 4,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profil Admin',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: theme.primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.admin_panel_settings,
                            size: 30,
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                authProvider.user?.name ?? 'Admin',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                authProvider.user?.email ??
                                    'admin@puskesmas.com',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.textTheme.bodySmall?.color,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Administrator',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Settings sections
            Text(
              'Pengaturan Aplikasi',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // General settings
            Card(
              child: Column(
                children: [
                  _buildSettingsItem(
                    context: context,
                    icon: Icons.notifications_outlined,
                    title: 'Notifikasi',
                    subtitle: 'Kelola pengaturan notifikasi',
                    onTap: () {
                      Navigator.pushNamed(context, '/notifications');
                    },
                  ),
                  const Divider(height: 1),
                  _buildSettingsItem(
                    context: context,
                    icon: Icons.help_outline,
                    title: 'Bantuan',
                    subtitle: 'FAQ dan informasi aplikasi',
                    onTap: () {
                      Navigator.pushNamed(context, '/help');
                    },
                  ),
                  const Divider(height: 1),
                  _buildSettingsItem(
                    context: context,
                    icon: Icons.history,
                    title: 'Riwayat Survei',
                    subtitle: 'Lihat riwayat survei yang telah dikirim',
                    onTap: () {
                      Navigator.pushNamed(context, '/survey-history');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // System settings
            Card(
              child: Column(
                children: [
                  _buildSettingsItem(
                    context: context,
                    icon: Icons.qr_code_scanner,
                    title: 'Scanner QR',
                    subtitle: 'Scan QR code untuk akses cepat',
                    onTap: () {
                      Navigator.pushNamed(context, '/qr-scanner');
                    },
                  ),
                  const Divider(height: 1),
                  _buildSettingsItem(
                    context: context,
                    icon: Icons.info_outline,
                    title: 'Tentang Aplikasi',
                    subtitle: 'Versi dan informasi aplikasi',
                    onTap: () => _showAboutDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Logout section
            Card(
              child: _buildSettingsItem(
                context: context,
                icon: Icons.logout,
                title: 'Keluar',
                subtitle: 'Logout dari akun admin',
                onTap: () => _showLogoutDialog(context, authProvider),
                iconColor: Colors.red,
                textColor: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    final theme = Theme.of(context);
    final defaultColor = theme.textTheme.bodyLarge?.color;

    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? theme.primaryColor,
        size: 24,
      ),
      title: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: textColor ?? defaultColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color:
              textColor?.withOpacity(0.7) ?? theme.textTheme.bodySmall?.color,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: textColor?.withOpacity(0.5) ?? theme.textTheme.bodySmall?.color,
      ),
      onTap: onTap,
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Puskesmas Care',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.health_and_safety,
          size: 32,
          color: Theme.of(context).primaryColor,
        ),
      ),
      children: [
        const Text(
          'Aplikasi survei kepuasan layanan Puskesmas yang memungkinkan pasien untuk memberikan feedback dan admin untuk memantau statistik secara real-time.',
        ),
      ],
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun admin? '
          'Anda akan kembali ke halaman login.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await authProvider.logout();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
