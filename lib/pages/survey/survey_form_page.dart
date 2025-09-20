import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/cluster.dart';
import '../../models/survey.dart';
import '../../providers/survey_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../models/notification.dart' as app_notif;
import '../../widgets/rating_stars.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_widget.dart';

class SurveyFormPage extends StatefulWidget {
  final Cluster cluster;

  const SurveyFormPage({
    super.key,
    required this.cluster,
  });

  @override
  State<SurveyFormPage> createState() => _SurveyFormPageState();
}

class _SurveyFormPageState extends State<SurveyFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();
  late List<SurveyQuestion> _questions;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _questions = widget.cluster.defaultQuestions
        .map((q) => SurveyQuestion(
              id: q.id,
              text: q.text,
              rating: 0,
              comment: q.comment,
            ))
        .toList();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surveyProvider = Provider.of<SurveyProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Survei ${widget.cluster.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(),
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isSubmitting,
        message: 'Menyimpan survei...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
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
                        theme.primaryColor.withOpacity(0.1),
                        theme.primaryColor.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getClusterIcon(widget.cluster.id),
                            size: 32,
                            color: theme.primaryColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.cluster.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.cluster.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Instructions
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
                          'Berikan penilaian 1-5 bintang untuk setiap pertanyaan. Semakin tinggi bintang, semakin puas Anda dengan layanan.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Questions
                Text(
                  'Pertanyaan Survei',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                ..._questions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final question = entry.value;

                  return _buildQuestionCard(question, index);
                }).toList(),

                const SizedBox(height: 24),

                // Feedback section
                Text(
                  'Feedback Tambahan',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Berikan saran atau masukan untuk perbaikan layanan (opsional)',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _feedbackController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Tuliskan feedback Anda di sini...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 32),

                // Submit button
                CustomButton(
                  text: 'Kirim Survei',
                  onPressed: _canSubmit()
                      ? () => _submitSurvey(surveyProvider, authProvider)
                      : null,
                  isLoading: _isSubmitting,
                  width: double.infinity,
                ),
                const SizedBox(height: 16),

                // Error message
                if (surveyProvider.error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: theme.colorScheme.error.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline,
                            color: theme.colorScheme.error, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            surveyProvider.error ?? 'Terjadi kesalahan',
                            style: TextStyle(color: theme.colorScheme.error),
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

  Widget _buildQuestionCard(SurveyQuestion question, int index) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    question.text,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Rating stars
            Center(
              child: RatingStars(
                initialRating: question.rating,
                onRatingChanged: (rating) {
                  setState(() {
                    _questions[index] = question.copyWith(rating: rating);
                  });
                },
                size: 40,
                activeColor: Colors.amber,
                inactiveColor: Colors.grey.shade300,
              ),
            ),
            const SizedBox(height: 8),

            // Rating labels
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sangat Tidak Puas',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
                Text(
                  'Sangat Puas',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _canSubmit() {
    return _questions.every((q) => q.rating > 0);
  }

  Future<void> _submitSurvey(
      SurveyProvider surveyProvider, AuthProvider authProvider) async {
    if (_formKey.currentState == null || !_formKey.currentState!.validate())
      return;
    if (!_canSubmit()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap isi semua pertanyaan survei'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Check if user is logged in
    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda harus login terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await surveyProvider.createSurvey(
        authProvider.user!.id,
        widget.cluster.id,
        _questions,
        _feedbackController.text.trim().isEmpty
            ? null
            : _feedbackController.text.trim(),
      );

      if (mounted) {
        // Tambahkan notifikasi untuk admin
        final notificationProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        await notificationProvider.addNotification(
          app_notif.NotificationItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: 'Survei Baru Dikirim',
            message:
                'Survei untuk klaster "${widget.cluster.name}" telah dikirim.',
            type: app_notif.NotificationType.survey,
            createdAt: DateTime.now(),
            actionUrl: '/admin',
            data: {
              'clusterId': widget.cluster.id,
            },
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Survei berhasil dikirim! Terima kasih atas feedback Anda.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim survei: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Informasi Survei'),
        content: const Text(
          'Survei ini bertujuan untuk meningkatkan kualitas layanan Puskesmas. '
          'Data yang Anda berikan akan digunakan untuk evaluasi dan perbaikan layanan. '
          'Terima kasih atas partisipasi Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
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
}
