import 'package:cloud_firestore/cloud_firestore.dart';

class OfficialExam {
  final String id;
  final String title;
  final int year;
  final String? examName;

  OfficialExam({
    required this.id,
    required this.title,
    required this.year,
    this.examName,
  });

  factory OfficialExam.fromFirestore(DocumentSnapshot doc) {
    int parsedYear = 0;
    try {
      final yearString = doc.id.split('-').first;
      parsedYear = int.tryParse(yearString) ?? 0;
    } catch (e) {
      parsedYear = 0;
    }

    final data = doc.data() as Map<String, dynamic>;
    return OfficialExam(
      id: doc.id,
      title: doc.id, // Using the ID as the title as per user's example
      year: parsedYear,
      examName: data['examName'] as String?,
    );
  }
}
