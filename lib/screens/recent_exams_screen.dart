import 'package:examen_test/widgets/recent_exam_card.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:examen_test/models/quiz_result.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';

class RecentExamsScreen extends StatefulWidget {
  final User user;

  const RecentExamsScreen({super.key, required this.user});

  @override
  _RecentExamsScreenState createState() => _RecentExamsScreenState();
}

class _RecentExamsScreenState extends State<RecentExamsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Stream<List<QuizResult>> _recentQuizzesStream;

  @override
  void initState() {
    super.initState();
    _recentQuizzesStream = _firestoreService.getRecentQuizzes(widget.user.uid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Exámenes Recientes'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<QuizResult>>(
        stream: _recentQuizzesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No has realizado exámenes en el último mes.'));
          }

          final quizzes = snapshot.data!;
          final groupedQuizzes = groupBy(quizzes, (QuizResult quiz) {
            return DateFormat.yMd('es_ES').format(quiz.timestamp);
          });

          return ListView.builder(
            itemCount: groupedQuizzes.length,
            itemBuilder: (context, index) {
              final date = groupedQuizzes.keys.elementAt(index);
              final quizzesForDay = groupedQuizzes[date]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFF1F2F6),
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    child: Text(
                      date,
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: quizzesForDay.length,
                    itemBuilder: (context, index) {
                      final quiz = quizzesForDay[index];
                      return Dismissible(
                        key: Key(quiz.id!),
                        direction: DismissDirection.endToStart,
                        dismissThresholds: const {
                          DismissDirection.endToStart: 0.2
                        },
                        confirmDismiss: (direction) async {
                          return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                backgroundColor: const Color(0xFFF8F9FA),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                title: Text(
                                  "¿Deseas eliminar este examen del historial?",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                actionsAlignment: MainAxisAlignment.spaceEvenly,
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: Text(
                                      "CANCELAR",
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        color:
                                            Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          Theme.of(context).colorScheme.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      "ELIMINAR",
                                      style: TextStyle(
                                          fontFamily: 'Montserrat',
                                          color: Colors.white),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        onDismissed: (direction) {
                          _firestoreService.deleteRecentQuiz(
                              widget.user.uid, quiz.id!);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Examen eliminado'),
                            ),
                          );
                        },
                        background: Container(
                          color: Colors.transparent,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Icon(
                            Icons.delete,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        child: RecentExamCard(quiz: quiz),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}