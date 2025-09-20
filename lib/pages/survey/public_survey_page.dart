import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cluster_provider.dart';
import '../../widgets/cluster_card.dart';
import 'public_survey_form_page.dart';
import '../../providers/public_user_provider.dart';

class PublicSurveyPage extends StatefulWidget {
  const PublicSurveyPage({super.key});

  @override
  State<PublicSurveyPage> createState() => _PublicSurveyPageState();
}

class _PublicSurveyPageState extends State<PublicSurveyPage> {
  @override
  void initState() {
    super.initState();
    // Cluster data sudah dimuat langsung dari ClusterService.clusters
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clusterProvider = Provider.of<ClusterProvider>(context);
    final publicUserProvider = Provider.of<PublicUserProvider>(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _showExitDialog();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Puskesmas Care'),
          backgroundColor: theme.primaryColor,
          elevation: 4,
          foregroundColor: Colors.white,
          actions: [
            // QR Scanner button
            IconButton(
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: () {
                Navigator.pushNamed(context, '/qr-scanner');
              },
              tooltip: 'Scan QR Code',
            ),
            // Admin login button
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () {
                Navigator.pushNamed(context, '/login');
              },
              tooltip: 'Login Admin',
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.primaryColor,
                      theme.primaryColor.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat Datang di',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    Text(
                      'Puskesmas Care III Demak',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pilih layanan untuk mengisi survei kepuasan',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.primaryColor.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: theme.primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Survei ini bertujuan untuk meningkatkan kualitas layanan Puskesmas. Data yang Anda berikan akan digunakan untuk evaluasi dan perbaikan layanan.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Cluster services
              Text(
                'Layanan Kesehatan',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Cluster cards
              if (clusterProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ...clusterProvider.clusters.map((cluster) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ClusterCard(
                      cluster: cluster,
                      onTap: () async {
                        if (!publicUserProvider.isRegistered) {
                          final goRegister = await _showRegisterPrompt();
                          if (goRegister != true) return;
                          if (!mounted) return;
                          await Navigator.pushNamed(context, '/register');
                        }
                        if (!mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PublicSurveyFormPage(cluster: cluster),
                          ),
                        );
                      },
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Survei'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari halaman survei? '
          'Anda akan kembali ke halaman utama.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showRegisterPrompt() async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrasi Diperlukan'),
        content: const Text(
          'Untuk mengisi survei, silakan registrasi terlebih dahulu agar data Anda tersimpan di riwayat dan dapat dipantau admin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nanti'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Daftar Sekarang'),
          ),
        ],
      ),
    );
  }
}
