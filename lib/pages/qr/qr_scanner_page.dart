import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/cluster_provider.dart';
import '../survey/survey_form_page.dart';

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  MobileScannerController controller = MobileScannerController();
  bool isScanning = true;
  String? scannedData;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: () => _pickImageFromGallery(),
            tooltip: 'Pilih dari Galeri',
          ),
          IconButton(
            icon: Icon(isScanning ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              setState(() {
                isScanning = !isScanning;
              });
              if (isScanning) {
                controller.start();
              } else {
                controller.stop();
              }
            },
            tooltip: isScanning ? 'Pause Scan' : 'Resume Scan',
          ),
        ],
      ),
      body: Stack(
        children: [
          // QR Scanner
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),

          // Instructions
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.qr_code_scanner,
                    color: theme.primaryColor,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Arahkan kamera ke QR Code',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'QR Code akan otomatis terdeteksi untuk mengisi survei',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Flash toggle
                FloatingActionButton(
                  onPressed: () async {
                    await controller.toggleTorch();
                  },
                  backgroundColor: Colors.black.withOpacity(0.7),
                  child: const Icon(Icons.flash_on, color: Colors.white),
                ),

                // Manual input
                FloatingActionButton(
                  onPressed: _showManualInputDialog,
                  backgroundColor: theme.primaryColor,
                  child: const Icon(Icons.keyboard, color: Colors.white),
                ),

                // Gallery
                FloatingActionButton(
                  onPressed: () async {
                    await controller.stop();
                    // TODO: Implement gallery picker
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Fitur galeri akan segera hadir!'),
                      ),
                    );
                    await controller.start();
                  },
                  backgroundColor: Colors.black.withOpacity(0.7),
                  child: const Icon(Icons.photo_library, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty && isScanning) {
      final String? code = barcodes.first.rawValue;
      if (code != null) {
        setState(() {
          isScanning = false;
          scannedData = code;
        });
        controller.stop();
        _handleScannedData(code);
      }
    }
  }

  void _handleScannedData(String data) {
    try {
      // Parse QR code data (format: "cluster_id:cluster_name")
      final parts = data.split(':');
      if (parts.length >= 2) {
        final clusterId = parts[0];

        // Find cluster by ID
        final clusterProvider =
            Provider.of<ClusterProvider>(context, listen: false);
        final cluster = clusterProvider.getClusterById(clusterId);

        if (cluster != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SurveyFormPage(cluster: cluster),
            ),
          );
        } else {
          _showErrorDialog('QR Code tidak valid. Klaster tidak ditemukan.');
        }
      } else {
        _showErrorDialog('Format QR Code tidak valid.');
      }
    } catch (e) {
      _showErrorDialog('Terjadi kesalahan saat memproses QR Code: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                isScanning = true;
              });
              controller.start();
            },
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  void _showManualInputDialog() {
    final TextEditingController codeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Input Manual'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Masukkan kode klaster secara manual:'),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'Kode Klaster',
                hintText: 'contoh: cluster_1',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (codeController.text.isNotEmpty) {
                _handleScannedData(codeController.text);
              }
            },
            child: const Text('Lanjut'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image != null) {
        // Simulasi pemrosesan QR code dari gambar
        _showProcessingDialog();

        // Simulasi delay untuk pemrosesan
        await Future.delayed(const Duration(seconds: 2));

        if (mounted) {
          Navigator.pop(context); // Tutup dialog processing

          // Simulasi hasil scan (bisa diganti dengan library QR code reader yang sesungguhnya)
          final randomClusterId =
              'cluster_${(DateTime.now().millisecondsSinceEpoch % 5) + 1}';
          _handleScannedData(randomClusterId);
        }
      } else {
        // User membatalkan pemilihan gambar
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pemilihan gambar dibatalkan'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Gagal memilih gambar dari galeri: $e');
      }
    }
  }

  void _showProcessingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text('Memproses QR Code dari gambar...'),
          ],
        ),
      ),
    );
  }
}
