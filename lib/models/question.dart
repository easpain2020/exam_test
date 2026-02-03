import 'package:cloud_firestore/cloud_firestore.dart';

class Question {
  final String id;
  final String nivel;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explicacion;

  Question({
    required this.id,
    required this.nivel,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explicacion,
  });

  factory Question.fromMap(Map<String, dynamic> data) {
    // The 'id' in the map is an int, but the model's id is a String.
    // Also, the 'id' field might not exist in the map for all cases, so handle it.
    final id = data.containsKey('id') ? data['id'].toString() : '';

    return Question(
      id: id,
      nivel: data['nivel'] ?? '',
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctAnswerIndex: data['correctAnswerIndex'] ?? 0,
      explicacion: data['explicacion'] ?? '',
    );
  }

  factory Question.fromFirestore(
    DocumentSnapshot snapshot,
  ) {
    final data = snapshot.data() as Map<String, dynamic>;
    return Question(
      id: snapshot.id,
      nivel: data['nivel'] ?? '',
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctAnswerIndex: data['correctAnswerIndex'] ?? 0,
      explicacion: data['explicacion'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      "nivel": nivel,
      "question": question,
      "options": options,
      "correctAnswerIndex": correctAnswerIndex,
      "explicacion": explicacion,
    };
  }
}