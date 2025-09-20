import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/survey.dart';
import '../models/survey_result.dart';

class LocalStorageService {
  static const String _surveysKey = 'surveys';
  static const String _surveyResultsKey = 'survey_results';

  static LocalStorageService? _instance;
  static LocalStorageService get instance {
    _instance ??= LocalStorageService._();
    return _instance!;
  }

  LocalStorageService._();

  // Simpan survei
  Future<void> saveSurvey(Survey survey) async {
    final prefs = await SharedPreferences.getInstance();
    final surveys = await getSurveys();
    surveys.add(survey);

    final surveysJson = surveys.map((s) => s.toJson()).toList();
    await prefs.setString(_surveysKey, jsonEncode(surveysJson));
  }

  // Ambil semua survei
  Future<List<Survey>> getSurveys() async {
    final prefs = await SharedPreferences.getInstance();
    final surveysString = prefs.getString(_surveysKey);

    if (surveysString == null) return [];

    final List<dynamic> surveysJson = jsonDecode(surveysString);
    return surveysJson.map((json) => Survey.fromJson(json)).toList();
  }

  // Update survei
  Future<void> updateSurvey(Survey survey) async {
    final prefs = await SharedPreferences.getInstance();
    final surveys = await getSurveys();

    final index = surveys.indexWhere((s) => s.id == survey.id);
    if (index != -1) {
      surveys[index] = survey;

      final surveysJson = surveys.map((s) => s.toJson()).toList();
      await prefs.setString(_surveysKey, jsonEncode(surveysJson));
    }
  }

  // Hapus survei
  Future<void> deleteSurvey(String surveyId) async {
    final prefs = await SharedPreferences.getInstance();
    final surveys = await getSurveys();

    surveys.removeWhere((s) => s.id == surveyId);

    final surveysJson = surveys.map((s) => s.toJson()).toList();
    await prefs.setString(_surveysKey, jsonEncode(surveysJson));
  }

  // Ambil survei berdasarkan cluster
  Future<List<Survey>> getSurveysByCluster(String clusterId) async {
    final surveys = await getSurveys();
    return surveys.where((s) => s.clusterId == clusterId).toList();
  }

  // Ambil survei yang selesai
  Future<List<Survey>> getCompletedSurveys() async {
    final surveys = await getSurveys();
    return surveys.where((s) => s.isCompleted).toList();
  }

  // Ambil survei yang belum selesai
  Future<List<Survey>> getPendingSurveys() async {
    final surveys = await getSurveys();
    return surveys.where((s) => !s.isCompleted).toList();
  }

  // Hitung statistik dashboard
  Future<DashboardStats> getDashboardStats() async {
    try {
      final surveys = await getSurveys();
      final completedSurveys = surveys.where((s) => s.isCompleted).toList();

      if (completedSurveys.isEmpty) {
        return DashboardStats(
          totalSurveys: surveys.length,
          completedSurveys: 0,
          overallSatisfaction: 0.0,
          clusterResults: [],
          monthlyStats: {},
        );
      }

      // Hitung rating rata-rata per cluster
      final Map<String, List<Survey>> surveysByCluster = {};
      for (final survey in completedSurveys) {
        if (!surveysByCluster.containsKey(survey.clusterId)) {
          surveysByCluster[survey.clusterId] = [];
        }
        surveysByCluster[survey.clusterId]!.add(survey);
      }

      final List<SurveyResult> clusterResults = [];
      double totalRating = 0.0;
      int totalResponses = 0;

      surveysByCluster.forEach((clusterId, clusterSurveys) {
        double clusterRating = 0.0;
        int clusterResponses = 0;

        for (final survey in clusterSurveys) {
          for (final question in survey.questions) {
            clusterRating += question.rating;
            clusterResponses++;
          }
        }

        if (clusterResponses > 0) {
          final averageRating = clusterRating / clusterResponses;
          totalRating += averageRating * clusterResponses;
          totalResponses += clusterResponses;

          clusterResults.add(SurveyResult(
            clusterId: clusterId,
            clusterName: _getClusterName(clusterId),
            averageRating: averageRating,
            totalResponses: clusterSurveys.length,
            questionResults: [],
            periodStart: DateTime.now().subtract(const Duration(days: 30)),
            periodEnd: DateTime.now(),
          ));
        }
      });

      final overallSatisfaction =
          totalResponses > 0 ? totalRating / totalResponses : 0.0;

      // Hitung statistik bulanan (rating rata-rata per bulan)
      final Map<String, List<double>> monthlyRatings = {};
      for (final survey in completedSurveys) {
        final month = _getMonthName(survey.completedAt ?? survey.createdAt);
        if (!monthlyRatings.containsKey(month)) {
          monthlyRatings[month] = [];
        }

        // Hitung rating rata-rata untuk survei ini
        double surveyRating = 0.0;
        int questionCount = 0;
        for (final question in survey.questions) {
          surveyRating += question.rating;
          questionCount++;
        }
        if (questionCount > 0) {
          monthlyRatings[month]!.add(surveyRating / questionCount);
        }
      }

      final Map<String, int> monthlyStats = {};
      monthlyRatings.forEach((month, ratings) {
        if (ratings.isNotEmpty) {
          final averageRating =
              ratings.reduce((a, b) => a + b) / ratings.length;
          monthlyStats[month] =
              (averageRating * 10).round(); // Convert to int for chart
        }
      });

      return DashboardStats(
        totalSurveys: surveys.length,
        completedSurveys: completedSurveys.length,
        overallSatisfaction: overallSatisfaction,
        clusterResults: clusterResults,
        monthlyStats: monthlyStats,
      );
    } catch (e) {
      // Return empty stats jika ada error
      return DashboardStats(
        totalSurveys: 0,
        completedSurveys: 0,
        overallSatisfaction: 0.0,
        clusterResults: [],
        monthlyStats: {},
      );
    }
  }

  String _getClusterName(String clusterId) {
    switch (clusterId) {
      case 'cluster_1':
        return 'Manajemen';
      case 'cluster_2':
        return 'Ibu & Anak';
      case 'cluster_3':
        return 'Lansia';
      case 'cluster_4':
        return 'Kesehatan Masyarakat';
      case 'cluster_5':
        return 'Kesehatan Lingkungan';
      default:
        return 'Unknown';
    }
  }

  String _getMonthName(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return months[date.month - 1];
  }

  // Clear semua data (untuk testing)
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_surveysKey);
    await prefs.remove(_surveyResultsKey);
  }
}
