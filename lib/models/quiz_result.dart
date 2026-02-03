import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:examen_test/models/models.dart';

class QuizResult {
  final String? id;
  final Category category;
  final List<Question> questions;
  final double score;
  final int correctAnswers;
  final int incorrectAnswers;
  final int unansweredQuestions;
  final DateTime timestamp;
  final bool isOfficialExam;

  QuizResult({
    this.id,
    required this.category,
    required this.questions,
    required this.score,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.unansweredQuestions,
    required this.timestamp,
    this.isOfficialExam = false,
  });

  factory QuizResult.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuizResult(
      id: doc.id,
      category: Category(
        id: data['categoryId'] ?? '',
        name: data['categoryName'],
        description: '', // Descripcion puede ser vacía o cargarse por separado
        image: '', // Imagen puede ser vacía o cargarse por separado
      ),
      questions: (data['questionIds'] as List<dynamic>?)
              ?.map((id) => Question(
                  id: id,
                  nivel: '',
                  question: '',
                  options: [],
                  correctAnswerIndex: 0,
                  explicacion: ''))
              .toList() ??
          [],
      score: (data['score'] as num).toDouble(),
      correctAnswers: data['correctAnswers'] as int,
      incorrectAnswers: data['incorrectAnswers'] as int,
      unansweredQuestions: data['unansweredQuestions'] as int,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isOfficialExam: data['isOfficialExam'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'categoryName': category.name,
      'questionIds': questions.map((q) => q.id).toList(), // Save only question IDs
      'score': score,
      'correctAnswers': correctAnswers,
      'incorrectAnswers': incorrectAnswers,
      'unansweredQuestions': unansweredQuestions,
      'timestamp': Timestamp.fromDate(timestamp),
      'isOfficialExam': isOfficialExam,
    };
  }
}
