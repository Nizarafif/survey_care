import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'local_storage_service.dart';
import '../models/public_user.dart';
import '../services/public_user_service.dart';
import 'package:intl/intl.dart';

class ExportService {
  final LocalStorageService _storage = LocalStorageService.instance;
  final PublicUserService _publicUserService = PublicUserService();

  Future<Directory> _resolveExportDirectory(
      {StorageDirectory? preferred}) async {
    if (Platform.isAndroid) {
      try {
        final dirs = await getExternalStorageDirectories(
            type: preferred ?? StorageDirectory.documents);
        if (dirs != null && dirs.isNotEmpty) {
          final dir = dirs.first;
          if (!await dir.exists()) {
            await dir.create(recursive: true);
          }
          return dir;
        }
        final fallback = await getExternalStorageDirectory();
        if (fallback != null) {
          if (!await fallback.exists()) {
            await fallback.create(recursive: true);
          }
          return fallback;
        }
      } catch (_) {}
    }
    final docs = await getApplicationDocumentsDirectory();
    if (!await docs.exists()) {
      await docs.create(recursive: true);
    }
    return docs;
  }

  Future<File> exportSurveysToExcel() async {
    final surveys = await _storage.getSurveys();
    // Build map userId -> PublicUser for quick lookup
    final List<PublicUser> allUsers = await _publicUserService.getAllUsers();
    final Map<String, PublicUser> userIdToUser = {
      for (final u in allUsers) u.id: u,
    };
    final excel = Excel.createExcel();
    final sheet = excel['Surveys'];

    sheet.appendRow([
      'ID Survei',
      'Nama Pengisi',
      'Tempat Lahir',
      'Tanggal Lahir',
      'Alamat',
      'Cluster ID',
      'Created At',
      'Completed At',
      'Avg Rating',
      'Feedback',
    ]);

    for (final s in surveys) {
      final PublicUser? u = userIdToUser[s.userId];
      final String displayName = u?.name ?? s.userId;
      final String placeOfBirth = u?.placeOfBirth ?? 'N/A';
      final String dateOfBirth =
          u != null ? DateFormat('dd/MM/yyyy').format(u.dateOfBirth) : 'N/A';
      final String address = u?.address ?? 'N/A';
      sheet.appendRow([
        s.id,
        displayName,
        placeOfBirth,
        dateOfBirth,
        address,
        s.clusterId,
        s.createdAt.toIso8601String(),
        s.completedAt?.toIso8601String() ?? '',
        s.averageRating.toStringAsFixed(2),
        s.feedback ?? '',
      ]);
    }

    final bytes = excel.encode()!;

    // Mode tanpa dialog untuk Android 11+ (memerlukan MANAGE_EXTERNAL_STORAGE)
    if (Platform.isAndroid) {
      final base = Directory('/storage/emulated/0/Download/PuskesmasCare');
      if (!await base.exists()) {
        await base.create(recursive: true);
      }
      final file = File('${base.path}/surveys_export.xlsx');
      await file.writeAsBytes(bytes, flush: true);
      return file;
    }

    if (Platform.isAndroid) {
      throw Exception('Penyimpanan dibatalkan atau lokasi tidak dipilih');
    }

    final dir =
        await _resolveExportDirectory(preferred: StorageDirectory.documents);
    final file = File('${dir.path}/surveys_export.xlsx');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<File> exportSurveysToPdf() async {
    final surveys = await _storage.getSurveys();
    final List<PublicUser> allUsers = await _publicUserService.getAllUsers();
    final Map<String, PublicUser> userIdToUser = {
      for (final u in allUsers) u.id: u,
    };
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text('Laporan Survei',
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table.fromTextArray(
            headers: [
              'ID Survei',
              'Nama Pengisi',
              'Tempat Lahir',
              'Tanggal Lahir',
              'Alamat',
              'Cluster',
              'Dibuat',
              'Selesai',
              'Avg',
              'Feedback',
            ],
            data: surveys.map((s) {
              final PublicUser? u = userIdToUser[s.userId];
              final displayName = u?.name ?? s.userId;
              final placeOfBirth = u?.placeOfBirth ?? 'N/A';
              final dob = u != null
                  ? DateFormat('dd/MM/yyyy').format(u.dateOfBirth)
                  : 'N/A';
              final address = u?.address ?? 'N/A';
              return [
                s.id,
                displayName,
                placeOfBirth,
                dob,
                address,
                s.clusterId,
                s.createdAt.toIso8601String(),
                s.completedAt?.toIso8601String() ?? '-',
                s.averageRating.toStringAsFixed(2),
                s.feedback ?? '',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: pw.TextStyle(fontSize: 10),
            cellAlignment: pw.Alignment.centerLeft,
          ),
        ],
      ),
    );

    final pdfBytes = await pdf.save();

    if (Platform.isAndroid) {
      final base = Directory('/storage/emulated/0/Download/PuskesmasCare');
      if (!await base.exists()) {
        await base.create(recursive: true);
      }
      final file = File('${base.path}/surveys_export.pdf');
      await file.writeAsBytes(pdfBytes, flush: true);
      return file;
    }

    if (Platform.isAndroid) {
      throw Exception('Penyimpanan dibatalkan atau lokasi tidak dipilih');
    }

    final dir =
        await _resolveExportDirectory(preferred: StorageDirectory.documents);
    final file = File('${dir.path}/surveys_export.pdf');
    await file.writeAsBytes(pdfBytes);
    return file;
  }
}
