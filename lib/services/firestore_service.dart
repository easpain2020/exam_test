import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:examen_test/models/models.dart';
import 'package:examen_test/models/official_exam.dart';
import 'package:examen_test/models/user_profile.dart'; // Import the new UserProfile model
import 'dart:io'; // Required for File

class FirestoreService {
  Future<List<OfficialExam>> getOfficialExams() async {
    try {
      var snapshot = await _db
          .collection('examenes')
          .where('nivel', isEqualTo: 'oficial')
          .get();
      return snapshot.docs
          .map((doc) => OfficialExam.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error fetching official exams: $e');
      return [];
    }
  }

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<List<Category>> getCategories() async {
    try {
      var snapshot = await _db.collection('categories').get();
      if (snapshot.docs.isEmpty) {
        // This is a critical warning for the developer.
        // Categories must now be managed manually in the Firestore console.
        print('************************************************************');
        print('*** WARNING: The "categories" collection is empty.');
        print(
          '*** You must manually add category documents in the Firebase console for the app to work.',
        );
        print('************************************************************');
      }
      return snapshot.docs.map((doc) => Category.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error fetching categories: $e');
      rethrow;
    }
  }

  // Fetches a specified number of random questions for a given category and difficulty
  Future<List<Question>> getRandomQuestions({
    required String category,
    required int limit,
  }) async {
    var questions = <Question>[];

    // Query for questions matching the criteria
    var snapshot = await _db
        .collection('questions')
        .where('nivel', isEqualTo: category)
        .get();

    // Convert to a list of Question objects
    var allMatchingQuestions = snapshot.docs
        .map((doc) => Question.fromFirestore(doc))
        .toList();

    // Shuffle and take the requested number of questions
    allMatchingQuestions.shuffle();
    if (allMatchingQuestions.length > limit) {
      questions = allMatchingQuestions.sublist(0, limit);
    } else {
      questions = allMatchingQuestions;
    }

    return questions;
  }

  Future<List<Question>> getRandomQuestionsAcrossAllCategories({
    required int limit,
  }) async {
    var questions = <Question>[];

    var snapshot = await _db.collection('questions').get();

    var allMatchingQuestions = snapshot.docs
        .map((doc) => Question.fromFirestore(doc))
        .toList();

    allMatchingQuestions.shuffle();
    if (allMatchingQuestions.length > limit) {
      questions = allMatchingQuestions.sublist(0, limit);
    } else {
      questions = allMatchingQuestions;
    }

    return questions;
  }

  // Fetches a specified number of random questions for a given category across all difficulties
  Future<List<Question>> getRandomQuestionsForCategory({
    required String categoryName,
    required int limit,
  }) async {
    var questions = <Question>[];

    var snapshot = await _db
        .collection('questions')
        .where('nivel', isEqualTo: categoryName)
        .get();

    var allMatchingQuestions = snapshot.docs
        .map((doc) => Question.fromFirestore(doc))
        .toList();

    allMatchingQuestions.shuffle();
    if (allMatchingQuestions.length > limit) {
      questions = allMatchingQuestions.sublist(0, limit);
    } else {
      questions = allMatchingQuestions;
    }

    return questions;
  }

  // Uploads a flat list of questions to the top-level 'questions' collection
  Future<void> uploadQuestions(List<Question> questions) async {
    final WriteBatch batch = _db.batch();

    for (final question in questions) {
      final docRef = _db.collection('questions').doc();
      batch.set(docRef, question.toFirestore());
    }

    await batch.commit();
    print(
      '${questions.length} questions uploaded to the "questions" collection.',
    );
  }

  Future<String> saveQuizResult(String userId, QuizResult quizResult) async {
    final docRef = await _db
        .collection('users')
        .doc(userId)
        .collection('quizResults')
        .add(quizResult.toFirestore());
    return docRef.id;
  }

  Stream<List<QuizResult>> getQuizResults(String userId, {int? limit}) {
    Query query = _db
        .collection('users')
        .doc(userId)
        .collection('quizResults')
        .orderBy('timestamp', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => QuizResult.fromFirestore(doc)).toList(),
    );
  }

  Stream<List<QuizResult>> getLastQuizzes(String userId, {int? limit}) {
    Query query = _db
        .collection('users')
        .doc(userId)
        .collection('quizResults')
        .orderBy('timestamp', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => QuizResult.fromFirestore(doc)).toList(),
    );
  }

  Stream<List<QuizResult>> getRecentQuizzes(String userId) {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final thirtyDaysAgoTimestamp = Timestamp.fromDate(thirtyDaysAgo);

    return _db
        .collection('users')
        .doc(userId)
        .collection('quizResults')
        .where('timestamp', isGreaterThanOrEqualTo: thirtyDaysAgoTimestamp)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => QuizResult.fromFirestore(doc))
              .toList(),
        );
  }

  Future<List<QuizResult>> getAllQuizResults(String userId) async {
    final querySnapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('quizResults')
        .orderBy('timestamp', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => QuizResult.fromFirestore(doc))
        .toList();
  }

  // New method to get UserProfile as a Stream
  Stream<UserProfile> getUserProfile(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return UserProfile.fromFirestore(doc);
      } else {
        return UserProfile(uid: userId, email: '');
      }
    });
  }

  // New method to update UserProfile
  Future<void> updateUserProfile(String userId, UserProfile userProfile) async {
    await _db
        .collection('users')
        .doc(userId)
        .set(userProfile.toFirestore(), SetOptions(merge: true));
  }

  // Method to upload profile image to Firebase Storage
  Future<String?> uploadProfileImage(String userId, File imageFile) async {
    try {
      final ref = _storage.ref().child('profile_pictures').child('$userId.jpg');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask.whenComplete(() {});
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading profile image: $e');
      return null;
    }
  }

  Future<void> updateUserName(String userId, String newName) async {
    await _db.collection('users').doc(userId).update({'name': newName});
  }

  Future<void> addFavoriteQuestion(String userId, String questionId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorite_questions')
        .doc(questionId)
        .set({'timestamp': FieldValue.serverTimestamp()});
  }

  Future<void> removeFavoriteQuestion(String userId, String questionId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorite_questions')
        .doc(questionId)
        .delete();
  }

  Stream<List<String>> getFavoriteQuestionIds(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorite_questions')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  Future<Question> getQuestionById(String questionId) async {
    final doc = await _db.collection('questions').doc(questionId).get();
    return Question.fromFirestore(doc);
  }

  Future<List<Question>> getQuestionsByIds(List<String> questionIds) async {
    if (questionIds.isEmpty) {
      return [];
    }

    final List<Question> questions = [];
    // Firestore 'whereIn' query supports a maximum of 30 elements.
    for (var i = 0; i < questionIds.length; i += 30) {
      final sublist = questionIds.sublist(
        i,
        i + 30 > questionIds.length ? questionIds.length : i + 30,
      );
      try {
        final snapshot = await _db
            .collection('questions')
            .where(FieldPath.documentId, whereIn: sublist)
            .get();
        questions.addAll(
          snapshot.docs.map((doc) => Question.fromFirestore(doc)),
        );
      } catch (e) {
        // It's better to use a logging framework in a real app
      }
    }

    // The order of questions from whereIn is not guaranteed.
    // We need to reorder them based on the original list of IDs.
    final questionMap = {for (var q in questions) q.id: q};
    final orderedQuestions = questionIds
        .map((id) => questionMap[id])
        .where((q) => q != null)
        .cast<Question>()
        .toList();

    return orderedQuestions;
  }

  Future<List<Question>> getQuestionsForExam(String examId) async {
    try {
      var snapshot = await _db
          .collection('examenes')
          .doc(examId)
          .collection('questions')
          .get();
      return snapshot.docs.map((doc) => Question.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error fetching questions for exam $examId: $e');
      return [];
    }
  }

  Future<String> addFavoriteQuiz(
    String userId,
    Map<String, dynamic> quizData,
  ) async {
    final docRef = await _db
        .collection('users')
        .doc(userId)
        .collection('favorite_quizzes')
        .add({...quizData, 'timestamp': FieldValue.serverTimestamp()});
    return docRef.id;
  }

  Future<void> removeFavoriteQuiz(String userId, String quizId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorite_quizzes')
        .doc(quizId)
        .delete();
  }

  Stream<List<FavoriteQuiz>> getFavoriteQuizzes(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorite_quizzes')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FavoriteQuiz.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> deleteRecentQuiz(String userId, String quizId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('quizResults')
        .doc(quizId)
        .delete();
  }
}
