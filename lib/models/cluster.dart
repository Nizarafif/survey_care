import 'survey.dart';

class Cluster {
  final String id;
  final String name;
  final String description;
  final String icon;
  final List<String> services;
  final List<SurveyQuestion> defaultQuestions;

  Cluster({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.services,
    required this.defaultQuestions,
  });

  factory Cluster.fromJson(Map<String, dynamic> json) {
    return Cluster(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      services: List<String>.from(json['services']),
      defaultQuestions: (json['defaultQuestions'] as List)
          .map((q) => SurveyQuestion.fromJson(q))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'services': services,
      'defaultQuestions': defaultQuestions.map((q) => q.toJson()).toList(),
    };
  }
}

class ClusterService {
  static final List<Cluster> clusters = [
    Cluster(
      id: 'cluster_1',
      name: 'Manajemen',
      description: 'Layanan administrasi dan manajemen puskesmas',
      icon: 'assets/icons/management.png',
      services: <String>[
        'Pendaftaran',
        'Administrasi',
        'Informasi',
        'Pengaduan',
      ],
      defaultQuestions: [
        SurveyQuestion(
          id: 'q1_1',
          text:
              'Bagaimana tingkat kepuasan Anda terhadap pelayanan pendaftaran?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q1_2',
          text: 'Apakah petugas administrasi ramah dan membantu?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q1_3',
          text: 'Seberapa cepat proses administrasi selesai?',
          rating: 0,
        ),
      ],
    ),
    Cluster(
      id: 'cluster_2',
      name: 'Ibu & Anak',
      description: 'Layanan kesehatan untuk ibu hamil dan anak',
      icon: 'assets/icons/mother_child.png',
      services: <String>[
        'KIA (Kesehatan Ibu dan Anak)',
        'Imunisasi',
        'Gizi Balita',
        'Konseling',
      ],
      defaultQuestions: [
        SurveyQuestion(
          id: 'q2_1',
          text: 'Bagaimana kualitas pelayanan KIA yang Anda terima?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q2_2',
          text: 'Apakah jadwal imunisasi sesuai dan tepat waktu?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q2_3',
          text: 'Seberapa informatif konseling gizi yang diberikan?',
          rating: 0,
        ),
      ],
    ),
    Cluster(
      id: 'cluster_3',
      name: 'Dewasa & Lansia',
      description: 'Layanan kesehatan untuk dewasa dan lansia',
      icon: 'assets/icons/adult_elderly.png',
      services: <String>[
        'Poli Umum',
        'Poli Gigi',
        'Poli Mata',
        'Posyandu Lansia',
      ],
      defaultQuestions: [
        SurveyQuestion(
          id: 'q3_1',
          text: 'Bagaimana kualitas pemeriksaan medis yang Anda terima?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q3_2',
          text: 'Apakah dokter memberikan penjelasan yang jelas?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q3_3',
          text: 'Seberapa nyaman ruang pemeriksaan?',
          rating: 0,
        ),
      ],
    ),
    Cluster(
      id: 'cluster_4',
      name: 'Penanggulangan Penyakit',
      description: 'Layanan pencegahan dan penanganan penyakit',
      icon: 'assets/icons/disease_control.png',
      services: <String>[
        'Pencegahan',
        'Pengobatan',
        'Rehabilitasi',
        'Surveilans',
      ],
      defaultQuestions: [
        SurveyQuestion(
          id: 'q4_1',
          text: 'Bagaimana efektivitas program pencegahan penyakit?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q4_2',
          text: 'Apakah pengobatan yang diberikan sesuai kebutuhan?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q4_3',
          text: 'Seberapa baik koordinasi tim medis?',
          rating: 0,
        ),
      ],
    ),
    Cluster(
      id: 'cluster_5',
      name: 'Lintas Klaster',
      description: 'Layanan terintegrasi antar klaster',
      icon: 'assets/icons/integrated.png',
      services: <String>[
        'Rujukan',
        'Koordinasi',
        'Monitoring',
        'Evaluasi',
      ],
      defaultQuestions: [
        SurveyQuestion(
          id: 'q5_1',
          text: 'Bagaimana proses rujukan antar layanan?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q5_2',
          text: 'Apakah koordinasi antar tim berjalan lancar?',
          rating: 0,
        ),
        SurveyQuestion(
          id: 'q5_3',
          text: 'Seberapa responsif sistem monitoring?',
          rating: 0,
        ),
      ],
    ),
  ];
}
