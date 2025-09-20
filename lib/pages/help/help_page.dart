import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final List<FAQItem> _faqItems = [
    FAQItem(
      question: 'Bagaimana cara mengisi survei kepuasan?',
      answer:
          '1. Pilih layanan kesehatan yang ingin dinilai\n2. Isi survei dengan rating bintang (1-5)\n3. Berikan komentar jika diperlukan\n4. Klik "Kirim Survei" untuk menyimpan',
    ),
    FAQItem(
      question: 'Apa itu 5 klaster layanan kesehatan?',
      answer:
          '5 klaster meliputi:\n• Manajemen: Administrasi dan manajemen\n• Ibu & Anak: KIA, imunisasi, gizi\n• Dewasa & Lansia: Pelayanan dewasa\n• Penanggulangan Penyakit: P2M, surveilans\n• Lintas Klaster: Farmasi, laboratorium',
    ),
    FAQItem(
      question: 'Bagaimana cara scan QR Code?',
      answer:
          '1. Klik ikon QR scanner di beranda\n2. Arahkan kamera ke QR Code\n3. QR Code akan otomatis terdeteksi\n4. Atau gunakan input manual jika QR Code rusak',
    ),
    FAQItem(
      question: 'Apakah data survei saya aman?',
      answer:
          'Ya, data survei Anda disimpan dengan aman dan hanya digunakan untuk evaluasi kualitas layanan. Data pribadi tidak akan dibagikan kepada pihak ketiga.',
    ),
    FAQItem(
      question: 'Bagaimana cara melihat riwayat survei?',
      answer:
          'Fitur riwayat survei sedang dalam pengembangan dan akan segera hadir. Anda dapat melihat statistik survei di dashboard admin.',
    ),
    FAQItem(
      question: 'Apa yang harus dilakukan jika aplikasi error?',
      answer:
          '1. Restart aplikasi\n2. Pastikan koneksi internet stabil\n3. Update aplikasi ke versi terbaru\n4. Hubungi support jika masalah berlanjut',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bantuan'),
        backgroundColor: theme.primaryColor,
        elevation: 4,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareApp,
            tooltip: 'Bagikan Aplikasi',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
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
                children: [
                  Icon(
                    Icons.help_outline,
                    size: 60,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Pusat Bantuan',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Temukan jawaban untuk pertanyaan Anda',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Aksi Cepat',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    icon: Icons.phone,
                    title: 'Hubungi Kami',
                    subtitle: 'Telepon Support',
                    onTap: _callSupport,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickActionCard(
                    icon: Icons.email,
                    title: 'Email Support',
                    subtitle: 'Kirim Email',
                    onTap: _emailSupport,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // FAQ Section
            Text(
              'Pertanyaan yang Sering Diajukan',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            ..._faqItems.map((faq) => _buildFAQItem(faq)),

            const SizedBox(height: 24),

            // App Info
            _buildAppInfoCard(),

            const SizedBox(height: 24),

            // Contact Info
            _buildContactInfoCard(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQItem(FAQItem faq) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          faq.question,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              faq.answer,
              style: TextStyle(
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfoCard() {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Informasi Aplikasi',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Versi Aplikasi', '1.0.0'),
            _buildInfoRow('Platform', 'Android & iOS'),
            _buildInfoRow('Ukuran', '77 MB'),
            _buildInfoRow('Terakhir Update', '18 Sep 2025'),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoCard() {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.contact_support, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Kontak & Support',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildContactRow(
              icon: Icons.phone,
              title: 'Telepon',
              value: '0291-685606',
              onTap: _callSupport,
            ),
            _buildContactRow(
              icon: Icons.email,
              title: 'Email',
              value: 'puskesmasdemakiii@gmail.com',
              onTap: _emailSupport,
            ),
            _buildContactRow(
              icon: Icons.location_on,
              title: 'Alamat',
              value:
                  'Jl. Cemp. Raya, Katonsari, Kec. Demak, Kabupaten Demak, Jawa Tengah 59516',
              onTap: _openMaps,
            ),
            _buildContactRow(
              icon: Icons.access_time,
              title: 'Jam Operasional',
              value: 'Senin - Jumat: 07:30 - 12:00',
              onTap: null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  void _callSupport() async {
    const phoneNumber = 'tel:0291685606';
    if (await canLaunchUrl(Uri.parse(phoneNumber))) {
      await launchUrl(Uri.parse(phoneNumber));
    } else {
      _showSnackBar('Tidak dapat membuka aplikasi telepon');
    }
  }

  void _emailSupport() async {
    const email =
        'mailto:puskesmasdemakiii@gmail.com?subject=Bantuan Aplikasi Puskesmas Care';
    if (await canLaunchUrl(Uri.parse(email))) {
      await launchUrl(Uri.parse(email));
    } else {
      _showSnackBar('Tidak dapat membuka aplikasi email');
    }
  }

  void _openMaps() async {
    const mapsUrl =
        'https://maps.google.com/?q=Jl.+Cemp.+Raya,+Katonsari,+Kec.+Demak,+Kabupaten+Demak,+Jawa+Tengah+59516';
    if (await canLaunchUrl(Uri.parse(mapsUrl))) {
      await launchUrl(Uri.parse(mapsUrl));
    } else {
      _showSnackBar('Tidak dapat membuka aplikasi maps');
    }
  }

  void _shareApp() {
    Clipboard.setData(const ClipboardData(
        text:
            'Coba aplikasi Puskesmas Care - Survei Kepuasan Pasien yang modern!'));
    _showSnackBar('Link aplikasi disalin ke clipboard');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({
    required this.question,
    required this.answer,
  });
}
