import 'package:uuid/uuid.dart';
import '../models/survey.dart';
import '../models/survey_result.dart';
import 'local_storage_service.dart';

class SurveyService {
  // static const String _baseUrl = 'https://api.puskesmascare.com'; // Ganti dengan URL API yang sebenarnya
  final Uuid _uuid = const Uuid();
  final LocalStorageService _storage = LocalStorageService.instance;

  Future<Survey> createSurvey(String userId, String clusterId,
      List<SurveyQuestion> questions, String? feedback) async {
    // Simulasi API call
    await Future.delayed(const Duration(milliseconds: 500));

    final now = DateTime.now();
    final survey = Survey(
      id: _uuid.v4(),
      userId: userId,
      clusterId: clusterId,
      questions: questions,
      feedback: feedback,
      createdAt: now,
      completedAt: now, // Langsung ditandai sebagai completed
    );

    // Simpan ke local storage
    await _storage.saveSurvey(survey);
    return survey;
  }

  Future<void> updateSurveyQuestion(
      String surveyId, String questionId, int rating, String? comment) async {
    // Simulasi API call
    await Future.delayed(const Duration(milliseconds: 500));

    // Validasi rating
    if (rating < 1 || rating > 5) {
      throw Exception('Rating harus antara 1-5');
    }
  }

  Future<void> completeSurvey(String surveyId) async {
    // Simulasi API call
    await Future.delayed(const Duration(milliseconds: 500));

    // Update survei di local storage
    final surveys = await _storage.getSurveys();
    final survey = surveys.firstWhere((s) => s.id == surveyId);
    final completedSurvey = Survey(
      id: survey.id,
      userId: survey.userId,
      clusterId: survey.clusterId,
      questions: survey.questions,
      feedback: survey.feedback,
      createdAt: survey.createdAt,
      completedAt: DateTime.now(),
    );

    await _storage.updateSurvey(completedSurvey);
  }

  Future<List<Survey>> getUserSurveys(String userId) async {
    // Simulasi API call
    await Future.delayed(const Duration(milliseconds: 300));

    // Ambil data real dari local storage
    final surveys = await _storage.getSurveys();
    return surveys.where((s) => s.userId == userId).toList();
  }

  Future<List<Survey>> getAllSurveys() async {
    // Simulasi API call
    await Future.delayed(const Duration(milliseconds: 300));

    // Ambil semua data dari local storage
    return await _storage.getSurveys();
  }

  Future<List<SurveyResult>> getSurveyResults() async {
    // Simulasi API call
    await Future.delayed(const Duration(milliseconds: 300));

    // Ambil data real dari local storage
    final stats = await _storage.getDashboardStats();
    return stats.clusterResults;
  }

  Future<DashboardStats> getDashboardStats() async {
    // Simulasi API call
    await Future.delayed(const Duration(milliseconds: 300));

    // Ambil data real dari local storage
    return await _storage.getDashboardStats();
  }
}
