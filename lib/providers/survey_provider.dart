import 'package:flutter/foundation.dart';
import '../models/survey.dart';
import '../models/survey_result.dart';
import '../services/survey_service.dart';

class SurveyProvider with ChangeNotifier {
  List<Survey> _surveys = [];
  List<SurveyResult> _surveyResults = [];
  DashboardStats? _dashboardStats;
  bool _isLoading = false;
  String? _error;

  List<Survey> get surveys => _surveys;
  List<SurveyResult> get surveyResults => _surveyResults;
  DashboardStats? get dashboardStats => _dashboardStats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final SurveyService _surveyService = SurveyService();

  Future<void> createSurvey(String userId, String clusterId,
      List<SurveyQuestion> questions, String? feedback) async {
    _setLoading(true);
    _clearError();

    try {
      final survey = await _surveyService.createSurvey(
          userId, clusterId, questions, feedback);
      _surveys.add(survey);

      // Auto-refresh dashboard stats setelah survei dibuat
      await loadDashboardStats();

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateSurveyQuestion(
      String surveyId, String questionId, int rating, String? comment) async {
    _setLoading(true);
    _clearError();

    try {
      await _surveyService.updateSurveyQuestion(
          surveyId, questionId, rating, comment);

      final surveyIndex = _surveys.indexWhere((s) => s.id == surveyId);
      if (surveyIndex != -1) {
        final survey = _surveys[surveyIndex];
        final updatedQuestions = survey.questions.map((q) {
          if (q.id == questionId) {
            return q.copyWith(rating: rating, comment: comment);
          }
          return q;
        }).toList();

        _surveys[surveyIndex] = Survey(
          id: survey.id,
          userId: survey.userId,
          clusterId: survey.clusterId,
          questions: updatedQuestions,
          feedback: survey.feedback,
          createdAt: survey.createdAt,
          completedAt: survey.completedAt,
        );
      }

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> completeSurvey(String surveyId) async {
    _setLoading(true);
    _clearError();

    try {
      await _surveyService.completeSurvey(surveyId);

      final surveyIndex = _surveys.indexWhere((s) => s.id == surveyId);
      if (surveyIndex != -1) {
        final survey = _surveys[surveyIndex];
        _surveys[surveyIndex] = Survey(
          id: survey.id,
          userId: survey.userId,
          clusterId: survey.clusterId,
          questions: survey.questions,
          feedback: survey.feedback,
          createdAt: survey.createdAt,
          completedAt: DateTime.now(),
        );
      }

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUserSurveys(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      _surveys = await _surveyService.getUserSurveys(userId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllSurveys() async {
    _setLoading(true);
    _clearError();

    try {
      _surveys = await _surveyService.getAllSurveys();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadSurveyResults() async {
    _setLoading(true);
    _clearError();

    try {
      _surveyResults = await _surveyService.getSurveyResults();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadDashboardStats() async {
    _setLoading(true);
    _clearError();

    try {
      _dashboardStats = await _surveyService.getDashboardStats();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Survey? getSurveyById(String surveyId) {
    try {
      return _surveys.firstWhere((s) => s.id == surveyId);
    } catch (e) {
      return null;
    }
  }

  List<Survey> getSurveysByCluster(String clusterId) {
    return _surveys.where((s) => s.clusterId == clusterId).toList();
  }

  List<Survey> getCompletedSurveys() {
    return _surveys.where((s) => s.isCompleted).toList();
  }

  List<Survey> getPendingSurveys() {
    return _surveys.where((s) => !s.isCompleted).toList();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Method untuk refresh dashboard secara manual
  Future<void> refreshDashboard() async {
    await loadDashboardStats();
  }
}
