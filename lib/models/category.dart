import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String name;
  final String description;
  final String image;
  final int questionCount;
  final int timeLimitMinutes;

  Category({
    required this.id,
    required this.name,
    this.description = '',
    this.image = 'assets/flag.png',
    this.questionCount = 0,
    this.timeLimitMinutes = 0,
  });

  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return Category(
      id: doc.id,
      name: data?['name'] as String? ?? '',
      description: data?['description'] as String? ?? '',
      image: data?['image'] as String? ?? 'assets/flag.png',
      questionCount: data?['questionCount'] as int? ?? 0,
      timeLimitMinutes: data?['timeLimitMinutes'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      "name": name,
      "description": description,
      "image": image,
      "questionCount": questionCount,
      "timeLimitMinutes": timeLimitMinutes,
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? description,
    String? image,
    int? questionCount,
    int? timeLimitMinutes,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      image: image ?? this.image,
      questionCount: questionCount ?? this.questionCount,
      timeLimitMinutes: timeLimitMinutes ?? this.timeLimitMinutes,
    );
  }
}
