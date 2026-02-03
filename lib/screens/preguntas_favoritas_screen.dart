import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:examen_test/models/models.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:examen_test/screens/quiz_screen.dart';

class FavoriteQuestionsScreen extends StatefulWidget {
  final User user;

  const FavoriteQuestionsScreen({super.key, required this.user});

  @override
  _FavoriteQuestionsScreenState createState() =>
      _FavoriteQuestionsScreenState();
}

class _FavoriteQuestionsScreenState extends State<FavoriteQuestionsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preguntas Favoritas'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<String>>(
        stream: _firestoreService.getFavoriteQuestionIds(widget.user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tienes preguntas favoritas.'));
          }
          final questionIds = snapshot.data!;

          return FutureBuilder<List<Question>>(
            future: _firestoreService.getQuestionsByIds(questionIds),
            builder: (context, futureSnapshot) {
              if (futureSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (futureSnapshot.hasError) {
                return Center(child: Text('Error: ${futureSnapshot.error}'));
              }
              if (!futureSnapshot.hasData || futureSnapshot.data!.isEmpty) {
                return const Center(
                    child: Text('No se pudieron cargar las preguntas.'));
              }
              final questions = futureSnapshot.data!;

              return ListView.builder(
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final question = questions[index];
                  final questionDocId = questionIds[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuizScreen(
                            questions: [question],
                            user: widget.user,
                            showCorrectAnswer: true,
                          ),
                        ),
                      );
                    },
                    child: Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nivel ${question.nivel}',
                                    style: TextStyle(
                                      fontFamily: 'Montserrat',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    question.question,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "ID: ${question.id}",
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete,
                                  color:
                                      Theme.of(context).colorScheme.primary),
                              onPressed: () async {
                                await _firestoreService
                                    .removeFavoriteQuestion(
                                        widget.user.uid, questionDocId);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
