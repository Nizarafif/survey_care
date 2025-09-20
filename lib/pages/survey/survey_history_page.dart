import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/survey_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/public_user_provider.dart';
import '../../models/survey.dart';
import 'survey_detail_page.dart';

class SurveyHistoryPage extends StatefulWidget {
  const SurveyHistoryPage({super.key});

  @override
  State<SurveyHistoryPage> createState() => _SurveyHistoryPageState();
}

class _SurveyHistoryPageState extends State<SurveyHistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final surveys = Provider.of<SurveyProvider>(context, listen: false);
      final publicUser =
          Provider.of<PublicUserProvider>(context, listen: false);
      await publicUser.loadCurrentUser();
      if (auth.user != null) {
        final isAdmin = auth.user!.role.toString().contains('admin');
        if (isAdmin) {
          await surveys.loadAllSurveys();
        } else {
          await surveys.loadUserSurveys(auth.user!.id);
        }
      } else if (publicUser.currentUser != null) {
        await surveys.loadUserSurveys(publicUser.currentUser!.id);
      } else {
        // Jika tidak ada user (kasus langka), tampilkan semua sebagai fallback
        await surveys.loadAllSurveys();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surveyProvider = Provider.of<SurveyProvider>(context);

    final List<Survey> completed = surveyProvider.getCompletedSurveys();
    final List<Survey> pending = surveyProvider.getPendingSurveys();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Survei'),
        backgroundColor: theme.primaryColor,
        elevation: 4,
        foregroundColor: Colors.white,
      ),
      body: surveyProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : (completed.isEmpty && pending.isEmpty)
              ? _buildEmptyState(theme)
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (pending.isNotEmpty) ...[
                        Text(
                          'Belum Selesai',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...pending
                            .map((s) => _buildSurveyCard(s, theme, false))
                            .toList(),
                        const SizedBox(height: 24),
                      ],
                      if (completed.isNotEmpty) ...[
                        Text(
                          'Selesai',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...completed
                            .map((s) => _buildSurveyCard(s, theme, true))
                            .toList(),
                      ],
                    ],
                  ),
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
            Icon(Icons.history, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Belum Ada Riwayat',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Survei yang Anda isi akan tampil di sini.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurveyCard(Survey survey, ThemeData theme, bool isCompleted) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              (isCompleted ? Colors.green : Colors.orange).withOpacity(0.15),
          child: Icon(
            isCompleted ? Icons.check_circle : Icons.pending_actions,
            color: isCompleted ? Colors.green : Colors.orange,
          ),
        ),
        title: Text('Klaster: ${survey.clusterId}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              isCompleted
                  ? 'Rata-rata rating: ${survey.averageRating.toStringAsFixed(1)}'
                  : 'Belum selesai - ${survey.questions.where((q) => q.rating > 0).length}/${survey.questions.length} terisi',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 2),
            Text(
              'Dibuat: ${_formatDate(survey.createdAt)}' +
                  (isCompleted && survey.completedAt != null
                      ? ' • Selesai: ${_formatDate(survey.completedAt!)}'
                      : ''),
              style:
                  theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SurveyDetailPage(survey: survey),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final d = date;
    return '${_two(d.day)}/${_two(d.month)}/${d.year} ${_two(d.hour)}:${_two(d.minute)}';
  }

  String _two(int n) => n.toString().padLeft(2, '0');
}
