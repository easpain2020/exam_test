import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:examen_test/models/question.dart'; // Import the specific Question model

class Exam {
  final String? id;
  final String name;
  final String description;
  final String preguntas; // This seems to be a string like "5 preguntas"
  final List<Question> questions;

  Exam({
    this.id,
    required this.name,
    required this.description,
    required this.preguntas,
    required this.questions,
  });

  factory Exam.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return Exam(
      id: snapshot.id,
      name: data?['name'] ?? '',
      description: data?['description'] ?? '',
      preguntas: data?['preguntas'] ?? '',
      // Questions will be fetched from a subcollection, so this list will be empty initially
      questions: [], 
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      "name": name,
      "description": description,
      "preguntas": preguntas,
      // Questions will be stored in a subcollection, not directly in the exam document
    };
  }
}
