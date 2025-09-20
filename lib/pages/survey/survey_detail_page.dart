import 'package:flutter/material.dart';
import '../../models/survey.dart';
import 'package:provider/provider.dart';
import '../../providers/public_user_provider.dart';
import '../../providers/cluster_provider.dart';

class SurveyDetailPage extends StatelessWidget {
  final Survey survey;

  const SurveyDetailPage({super.key, required this.survey});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clusterProvider =
        Provider.of<ClusterProvider>(context, listen: false);
    final cluster = clusterProvider.getClusterById(survey.clusterId);

    final publicUserProvider =
        Provider.of<PublicUserProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Survei'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getClusterIcon(survey.clusterId),
                        color: theme.primaryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cluster?.name ?? 'Klaster: ${survey.clusterId}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Dibuat: ${_formatDateTime(survey.createdAt)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          if (survey.completedAt != null)
                            Text(
                              'Selesai: ${_formatDateTime(survey.completedAt!)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (survey.isCompleted ? Colors.green : Colors.orange)
                                .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        survey.isCompleted ? 'Selesai' : 'Belum Selesai',
                        style: TextStyle(
                          color:
                              survey.isCompleted ? Colors.green : Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Submitter info
            Text(
              'Data Pengisi',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final publicUser = publicUserProvider.currentUser;
              if (publicUser != null && publicUser.id == survey.userId) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.person, color: theme.primaryColor),
                            const SizedBox(width: 8),
                            Text(publicUser.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                )),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                            'Tempat/Tanggal Lahir: ${publicUser.placeOfBirth}, '
                            '${_two(publicUser.dateOfBirth.day)}-${_two(publicUser.dateOfBirth.month)}-${publicUser.dateOfBirth.year}'),
                        const SizedBox(height: 4),
                        Text('Alamat: ${publicUser.address}'),
                      ],
                    ),
                  ),
                );
              }
              return Card(
                child: ListTile(
                  leading: Icon(Icons.person, color: theme.primaryColor),
                  title: const Text('ID Pengisi'),
                  subtitle: Text(survey.userId),
                ),
              );
            }),

            const SizedBox(height: 16),

            // Questions and ratings
            Text(
              'Jawaban Pertanyaan',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...survey.questions.asMap().entries.map((entry) {
              final index = entry.key;
              final q = entry.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              q.text,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ...List.generate(5, (i) {
                            final active = i < q.rating;
                            return Padding(
                              padding: const EdgeInsets.only(right: 2),
                              child: Icon(
                                active ? Icons.star : Icons.star_border,
                                size: 20,
                                color: active ? Colors.amber : Colors.grey[400],
                              ),
                            );
                          }),
                          const SizedBox(width: 8),
                          Text('${q.rating}/5',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                      if (q.comment != null && q.comment!.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.blue.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              q.comment!,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 16),

            // Additional feedback
            Text(
              'Pesan / Feedback',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child:
                    survey.feedback == null || survey.feedback!.trim().isEmpty
                        ? Text(
                            'Tidak ada pesan tambahan',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                          )
                        : Text(
                            survey.feedback!,
                            style: theme.textTheme.bodyMedium,
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    final d = date;
    return '${_two(d.day)}/${_two(d.month)}/${d.year} ${_two(d.hour)}:${_two(d.minute)}';
  }

  String _two(int n) => n.toString().padLeft(2, '0');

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
