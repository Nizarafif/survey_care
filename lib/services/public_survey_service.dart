import 'package:uuid/uuid.dart';
import '../models/survey.dart';
import 'local_storage_service.dart';

class PublicSurveyService {
  static const Uuid _uuid = Uuid();
  static final LocalStorageService _storage = LocalStorageService.instance;

  // Simpan survei tanpa login (untuk pasien)
  static Future<Survey> createPublicSurvey({
    required String userId,
    required String clusterId,
    required List<SurveyQuestion> questions,
    String? feedback,
  }) async {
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
}
