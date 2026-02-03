import 'package:examen_test/widgets/exam_start_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:examen_test/models/models.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:examen_test/screens/quiz_screen.dart';
import 'package:intl/intl.dart';

class FavoriteQuizzesScreen extends StatefulWidget {
  final User user;

  const FavoriteQuizzesScreen({super.key, required this.user});

  @override
  _FavoriteQuizzesScreenState createState() => _FavoriteQuizzesScreenState();
}

class _FavoriteQuizzesScreenState extends State<FavoriteQuizzesScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exámenes Favoritos'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<FavoriteQuiz>>(
        stream: _firestoreService.getFavoriteQuizzes(widget.user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tienes exámenes favoritos.'));
          }
          final favoriteQuizzes = snapshot.data!;

          return ListView.builder(
            itemCount: favoriteQuizzes.length,
            itemBuilder: (context, index) {
              final favQuiz = favoriteQuizzes[index];

              Widget aptoWidget;
              Color aptoColor;

              if (favQuiz.totalQuestions > 0) {
                if (favQuiz.totalQuestions == 20) {
                  final bool isApto = favQuiz.score >= 8;
                  aptoColor =
                      isApto ? const Color(0xFF4CAF50) : const Color(0xFF9E2A2B);
                  aptoWidget = Text(isApto ? 'APTO' : 'NO APTO',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: aptoColor,
                          fontFamily: 'Montserrat'));
                } else if (favQuiz.totalQuestions == 100) {
                  final bool isApto = favQuiz.score >= 40;
                  aptoColor =
                      isApto ? const Color(0xFF4CAF50) : const Color(0xFF9E2A2B);
                  aptoWidget = Text(isApto ? 'APTO' : 'NO APTO',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: aptoColor,
                          fontFamily: 'Montserrat'));
                } else {
                  final double passingScore = favQuiz.totalQuestions * 0.5;
                  final bool isApto = favQuiz.score >= passingScore;
                  aptoColor =
                      isApto ? const Color(0xFF4CAF50) : const Color(0xFF9E2A2B);
                  aptoWidget = Text(isApto ? 'APTO' : 'NO APTO',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: aptoColor,
                          fontFamily: 'Montserrat'));
                }
              } else {
                aptoWidget = Text('N/A',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        fontFamily: 'Montserrat'));
                aptoColor = Colors.grey;
              }

              return GestureDetector(
                onTap: () {
                  final screenContext = context;
                  final dummyCategory = Category(
                    id: favQuiz.category,
                    name: favQuiz.category,
                    description: favQuiz.name,
                    image: '',
                  );

                  showDialog(
                    context: screenContext,
                    builder: (context) => ExamStartDialog(
                      category: dummyCategory,
                      onAccept: (selectedTime) async {
                        Navigator.pop(context); // Dismiss time dialog

                        showDialog(
                          context: screenContext,
                          barrierDismissible: false,
                          builder: (context) =>
                              const Center(child: CircularProgressIndicator()),
                        );

                        try {
                          final questions = await _firestoreService
                              .getQuestionsByIds(favQuiz.questionIds);

                          if (!mounted) return;
                          Navigator.pop(
                              screenContext); // Dismiss loading indicator

                          if (questions.isEmpty) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(screenContext).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'No se pudieron cargar las preguntas.')),
                            );
                          } else {
                            if (!mounted) return;
                            Navigator.push(
                              screenContext,
                              MaterialPageRoute(
                                builder: (context) => QuizScreen(
                                  user: widget.user,
                                  category: dummyCategory,
                                  questions: questions,
                                  timeLimit: selectedTime,
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (!mounted) return;
                          Navigator.pop(screenContext);
                          if (!mounted) return;
                          ScaffoldMessenger.of(screenContext).showSnackBar(
                            SnackBar(
                                content:
                                    Text('Error al cargar preguntas: $e')),
                          );
                        }
                      },
                    ),
                  );
                },
                child: Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                                'Nivel ${favQuiz.category}',
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text('Nota: ',
                                      style: TextStyle(
                                          fontFamily: 'Montserrat',
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.bold)),
                                  aptoWidget,
                                  const SizedBox(width: 8),
                                  Text(
                                    '|',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: aptoColor),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    favQuiz.score.toStringAsFixed(3),
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: aptoColor,
                                        fontFamily: 'Montserrat'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Guardado el ${DateFormat.yMd('es_ES').add_jm().format(favQuiz.timestamp.toDate())}',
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
                              color: Theme.of(context).colorScheme.primary),
                          onPressed: () async {
                            await _firestoreService.removeFavoriteQuiz(
                                widget.user.uid, favQuiz.id);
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
      ),
    );
  }
}
