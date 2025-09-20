class Survey {
  final String id;
  final String userId;
  final String clusterId;
  final List<SurveyQuestion> questions;
  final String? feedback;
  final DateTime createdAt;
  final DateTime? completedAt;

  Survey({
    required this.id,
    required this.userId,
    required this.clusterId,
    required this.questions,
    this.feedback,
    required this.createdAt,
    this.completedAt,
  });

  factory Survey.fromJson(Map<String, dynamic> json) {
    return Survey(
      id: json['id'],
      userId: json['userId'],
      clusterId: json['clusterId'],
      questions: (json['questions'] as List)
          .map((q) => SurveyQuestion.fromJson(q))
          .toList(),
      feedback: json['feedback'],
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'clusterId': clusterId,
      'questions': questions.map((q) => q.toJson()).toList(),
      'feedback': feedback,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  bool get isCompleted => completedAt != null;

  double get averageRating {
    if (questions.isEmpty) return 0.0;
    final totalRating = questions.fold<double>(0, (sum, q) => sum + q.rating);
    return totalRating / questions.length;
  }
}

class SurveyQuestion {
  final String id;
  final String text;
  final int rating;
  final String? comment;

  SurveyQuestion({
    required this.id,
    required this.text,
    required this.rating,
    this.comment,
  });

  factory SurveyQuestion.fromJson(Map<String, dynamic> json) {
    return SurveyQuestion(
      id: json['id'],
      text: json['text'],
      rating: json['rating'],
      comment: json['comment'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'rating': rating,
      'comment': comment,
    };
  }

  SurveyQuestion copyWith({
    String? id,
    String? text,
    int? rating,
    String? comment,
  }) {
    return SurveyQuestion(
      id: id ?? this.id,
      text: text ?? this.text,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
    );
  }
}

