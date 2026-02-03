import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteQuiz {
  final String id;
  final String name;
  final String category;
  final String difficulty;
  final List<String> questionIds;
  final Timestamp timestamp;
  final double score;
  final int totalQuestions;
  final int correctAnswers;

  FavoriteQuiz({
    required this.id,
    required this.name,
    required this.category,
    required this.difficulty,
    required this.questionIds,
    required this.timestamp,
    required this.score,
    required this.totalQuestions,
    required this.correctAnswers,
  });

  factory FavoriteQuiz.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return FavoriteQuiz(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      difficulty: data['difficulty'] ?? '',
      questionIds: List<String>.from(data['questionIds'] ?? []),
      timestamp: data['timestamp'] ?? Timestamp.now(),
      score: (data['score'] ?? 0.0).toDouble(),
      totalQuestions: data['totalQuestions'] ?? 0,
      correctAnswers: data['correctAnswers'] ?? 0,
    );
  }
}
