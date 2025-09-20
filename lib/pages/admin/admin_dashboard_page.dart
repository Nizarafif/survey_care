import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/survey_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../services/local_storage_service.dart';
import '../../services/export_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _currentIndex = 1; // Dashboard tab

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final surveyProvider =
          Provider.of<SurveyProvider>(context, listen: false);
      surveyProvider.loadDashboardStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surveyProvider = Provider.of<SurveyProvider>(context);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _showExitDialog();
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
              onPressed: () async {
                await surveyProvider.refreshDashboard();
              },
              tooltip: 'Refresh Data',
            ),
          ],
        ),
        body: _buildCurrentPage(theme, surveyProvider),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: theme.primaryColor,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPage(ThemeData theme, SurveyProvider surveyProvider) {
    switch (_currentIndex) {
      case 0:
        return _buildHomePage(theme);
      case 1:
        return surveyProvider.isLoading
            ? const LoadingWidget(message: 'Memuat data dashboard...')
            : _buildDashboardContent(theme, surveyProvider);
      case 2:
        return _buildSettingsPage(theme);
      default:
        return surveyProvider.isLoading
            ? const LoadingWidget(message: 'Memuat data dashboard...')
            : _buildDashboardContent(theme, surveyProvider);
    }
  }

  Widget _buildHomePage(ThemeData theme) {
    return SingleChildScrollView(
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

          // Action buttons
          Text(
            'Aksi Cepat',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showExitToSurveyDialog(),
                  icon: const Icon(Icons.poll_outlined, color: Colors.white),
                  label: const Text('Buka Survei'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
            onPressed: () {
                    Navigator.pushNamed(context, '/qr-scanner');
                  },
                  icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                  label: const Text('Scan QR'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsPage(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick settings
          Text(
            'Pengaturan Cepat',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.notifications_outlined,
                    color: theme.primaryColor,
                  ),
                  title: const Text('Notifikasi'),
                  subtitle: const Text('Kelola pengaturan notifikasi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushNamed(context, '/notifications');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.help_outline,
                    color: theme.primaryColor,
                  ),
                  title: const Text('Bantuan'),
                  subtitle: const Text('FAQ dan informasi aplikasi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushNamed(context, '/help');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.history,
                    color: theme.primaryColor,
                  ),
                  title: const Text('Riwayat Survei'),
                  subtitle:
                      const Text('Lihat riwayat survei yang telah dikirim'),
                  trailing: const Icon(Icons.chevron_right),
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
                ListTile(
                  leading: Icon(
                    Icons.download,
                    color: theme.primaryColor,
                  ),
                  title: const Text('Export Excel'),
                  subtitle: const Text('Unduh data survei sebagai .xlsx'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _exportExcel(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.picture_as_pdf,
                    color: theme.primaryColor,
                  ),
                  title: const Text('Export PDF'),
                  subtitle: const Text('Unduh data survei sebagai .pdf'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _exportPdf(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.qr_code_scanner,
                    color: theme.primaryColor,
                  ),
                  title: const Text('Scanner QR'),
                  subtitle: const Text('Scan QR code untuk akses cepat'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pushNamed(context, '/qr-scanner');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.info_outline,
                    color: theme.primaryColor,
                  ),
                  title: const Text('Tentang Aplikasi'),
                  subtitle: const Text('Versi dan informasi aplikasi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showAboutDialog(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Data management
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.delete_sweep,
                    color: Colors.red,
                  ),
                  title: const Text('Hapus Semua Data'),
                  subtitle: const Text('Reset dashboard ke keadaan kosong'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showClearDataDialog(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportExcel() async {
    try {
      final file = await ExportService().exportSurveysToExcel();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil mengekspor: ${file.path}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Gagal ekspor Excel: $e'),
            backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _exportPdf() async {
    try {
      final file = await ExportService().exportSurveysToPdf();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil mengekspor: ${file.path}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Gagal ekspor PDF: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showAboutDialog() {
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

  Widget _buildDashboardContent(
      ThemeData theme, SurveyProvider surveyProvider) {
    final dashboardStats = surveyProvider.dashboardStats;
    final hasData =
        dashboardStats != null && dashboardStats.clusterResults.isNotEmpty;

    if (!hasData) {
      return _buildEmptyState(theme);
    }

    return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Overview cards
          _buildOverviewCards(dashboardStats),
                      const SizedBox(height: 24),

                      // Charts section
                      Text(
                        'Grafik Kepuasan',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Cluster satisfaction chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kepuasan per Klaster',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 300,
                                child: _buildClusterSatisfactionChart(
                      dashboardStats.clusterResults,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Monthly trends chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Trend Bulanan',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 250,
                                child: _buildMonthlyTrendsChart(
                      dashboardStats.monthlyStats,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Cluster details
                      Text(
                        'Detail per Klaster',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

          ...dashboardStats.clusterResults
              .map((result) => _buildClusterDetailCard(result))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Empty state icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.analytics_outlined,
                size: 80,
                color: theme.primaryColor.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              'Dashboard Kosong',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColor,
              ),
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              'Belum ada data survei yang tersedia',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Instructions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue,
                    size: 24,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Cara mendapatkan data:',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '1. Buka halaman survei publik\n2. Minta pasien mengisi survei\n3. Data akan muncul secara real-time di dashboard ini',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.blue[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action button
            ElevatedButton.icon(
              onPressed: () => _showExitToSurveyDialog(),
              icon: const Icon(Icons.assignment),
              label: const Text('Lihat Halaman Survei'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildOverviewCards(dashboardStats) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Survei',
            dashboardStats.totalSurveys.toString(),
            Icons.assignment,
            theme.primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Selesai',
            dashboardStats.completedSurveys.toString(),
            Icons.check_circle,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Kepuasan',
            '${dashboardStats.overallSatisfaction.toStringAsFixed(1)}/5',
            Icons.star,
            Colors.amber,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Text(
                  value,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClusterSatisfactionChart(List<dynamic> clusterResults) {
    if (clusterResults.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada data untuk ditampilkan',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 5.0,
        barTouchData: BarTouchData(
          enabled: false,
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < clusterResults.length) {
                  final clusterName = clusterResults[value.toInt()].clusterName;
                  // Gunakan nama singkat untuk cluster
                  final shortName = _getShortClusterName(clusterName);

                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Transform.rotate(
                      angle: -0.4, // Rotasi -0.4 radian (sekitar -23 derajat)
                    child: Text(
                        shortName,
                      style: const TextStyle(
                          fontSize: 9,
                        fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize:
                  45, // Tambahkan space lebih untuk teks yang dirotasi
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                );
              },
              reservedSize: 30,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: clusterResults.asMap().entries.map((entry) {
          final index = entry.key;
          final result = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: result.averageRating,
                color: _getClusterColor(index),
                width: 20,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMonthlyTrendsChart(Map<String, int> monthlyStats) {
    final months = monthlyStats.keys.toList();
    final values = monthlyStats.values.toList();

    if (months.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada data untuk ditampilkan',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < months.length) {
                  return Text(
                    months[value.toInt()],
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                // Convert back to rating (divide by 10)
                final rating = value / 10;
                return Text(
                  rating.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 10),
                );
              },
              reservedSize: 30,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: values.asMap().entries.map((entry) {
              return FlSpot(entry.key.toDouble(), entry.value.toDouble());
            }).toList(),
            isCurved: true,
            color: Theme.of(context).primaryColor,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Theme.of(context).primaryColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClusterDetailCard(dynamic result) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getClusterIcon(result.clusterId),
                    color: theme.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result.clusterName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  children: [
                    ...List.generate(5, (index) {
                      final isActive = index < result.averageRating.round();
                      return Icon(
                        isActive ? Icons.star : Icons.star_border,
                        size: 16,
                        color: isActive ? Colors.amber : Colors.grey,
                      );
                    }),
                    const SizedBox(width: 8),
                    Text(
                      result.averageRating.toStringAsFixed(1),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildDetailItem('Respons', result.totalResponses.toString()),
                const SizedBox(width: 24),
                _buildDetailItem(
                    'Rating', '${result.averageRating.toStringAsFixed(1)}/5'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getClusterColor(int index) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
    ];
    return colors[index % colors.length];
  }

  String _getShortClusterName(String clusterName) {
    switch (clusterName) {
      case 'Manajemen':
        return 'Manajemen';
      case 'Ibu & Anak':
        return 'Ibu & Anak';
      case 'Lansia':
        return 'Lansia';
      case 'Kesehatan Masyarakat':
        return 'Kesmas';
      case 'Kesehatan Lingkungan':
        return 'Kesling';
      default:
        return clusterName.length > 6
            ? '${clusterName.substring(0, 6)}...'
            : clusterName;
    }
  }

  IconData _getClusterIcon(String clusterId) {
    switch (clusterId) {
      case 'cluster_1':
        return Icons.manage_accounts;
      case 'cluster_2':
        return Icons.child_care;
      case 'cluster_3':
        return Icons.elderly;
      case 'cluster_4':
        return Icons.medical_services;
      case 'cluster_5':
        return Icons.integration_instructions;
      default:
        return Icons.health_and_safety;
    }
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Data'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus semua data survei? '
          'Tindakan ini tidak dapat dibatalkan dan akan mengembalikan dashboard ke keadaan kosong.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _clearAllData();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _clearAllData() async {
    try {
      await LocalStorageService.instance.clearAllData();
      final surveyProvider =
          Provider.of<SurveyProvider>(context, listen: false);
      await surveyProvider.refreshDashboard();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Semua data berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showExitToSurveyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar ke Halaman Survei'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari dashboard admin dan menuju halaman survei? '
          'Anda akan kehilangan akses ke dashboard admin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/survey');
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

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Dashboard'),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari dashboard admin? '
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
}
