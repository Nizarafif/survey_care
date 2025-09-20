class SurveyResult {
  final String clusterId;
  final String clusterName;
  final double averageRating;
  final int totalResponses;
  final List<QuestionResult> questionResults;
  final DateTime periodStart;
  final DateTime periodEnd;

  SurveyResult({
    required this.clusterId,
    required this.clusterName,
    required this.averageRating,
    required this.totalResponses,
    required this.questionResults,
    required this.periodStart,
    required this.periodEnd,
  });

  factory SurveyResult.fromJson(Map<String, dynamic> json) {
    return SurveyResult(
      clusterId: json['clusterId'],
      clusterName: json['clusterName'],
      averageRating: json['averageRating'].toDouble(),
      totalResponses: json['totalResponses'],
      questionResults: (json['questionResults'] as List)
          .map((q) => QuestionResult.fromJson(q))
          .toList(),
      periodStart: DateTime.parse(json['periodStart']),
      periodEnd: DateTime.parse(json['periodEnd']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clusterId': clusterId,
      'clusterName': clusterName,
      'averageRating': averageRating,
      'totalResponses': totalResponses,
      'questionResults': questionResults.map((q) => q.toJson()).toList(),
      'periodStart': periodStart.toIso8601String(),
      'periodEnd': periodEnd.toIso8601String(),
    };
  }
}

class QuestionResult {
  final String questionId;
  final String questionText;
  final double averageRating;
  final Map<int, int> ratingDistribution; // rating -> count
  final List<String> comments;

  QuestionResult({
    required this.questionId,
    required this.questionText,
    required this.averageRating,
    required this.ratingDistribution,
    required this.comments,
  });

  factory QuestionResult.fromJson(Map<String, dynamic> json) {
    return QuestionResult(
      questionId: json['questionId'],
      questionText: json['questionText'],
      averageRating: json['averageRating'].toDouble(),
      ratingDistribution: Map<int, int>.from(json['ratingDistribution']),
      comments: List<String>.from(json['comments']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'questionText': questionText,
      'averageRating': averageRating,
      'ratingDistribution': ratingDistribution,
      'comments': comments,
    };
  }
}

class DashboardStats {
  final int totalSurveys;
  final int completedSurveys;
  final double overallSatisfaction;
  final List<SurveyResult> clusterResults;
  final Map<String, int> monthlyStats;

  DashboardStats({
    required this.totalSurveys,
    required this.completedSurveys,
    required this.overallSatisfaction,
    required this.clusterResults,
    required this.monthlyStats,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalSurveys: json['totalSurveys'],
      completedSurveys: json['completedSurveys'],
      overallSatisfaction: json['overallSatisfaction'].toDouble(),
      clusterResults: (json['clusterResults'] as List)
          .map((r) => SurveyResult.fromJson(r))
          .toList(),
      monthlyStats: Map<String, int>.from(json['monthlyStats']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalSurveys': totalSurveys,
      'completedSurveys': completedSurveys,
      'overallSatisfaction': overallSatisfaction,
      'clusterResults': clusterResults.map((r) => r.toJson()).toList(),
      'monthlyStats': monthlyStats,
    };
  }
}

