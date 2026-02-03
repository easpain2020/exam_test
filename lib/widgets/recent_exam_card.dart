import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:examen_test/models/quiz_result.dart';

class RecentExamCard extends StatelessWidget {
  final QuizResult quiz;

  const RecentExamCard({super.key, required this.quiz});

  @override
  Widget build(BuildContext context) {
    final bool isApto = quiz.score >= 5.0;
    final Color colorApto = isApto ? const Color(0xFF4CAF50) : const Color(0xFF9E2A2B);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 10,
              color: colorApto,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          quiz.isOfficialExam
                              ? quiz.category.name ?? 'Desconocido'
                              : 'Nivel ${quiz.category.name ?? 'Desconocido'}',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: colorApto,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isApto ? 'Apto' : 'No Apto',
                            style: const TextStyle(
                              fontFamily: 'Montserrat',
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                                          const SizedBox(height: 8),
                                          IntrinsicHeight(
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        'Puntuación: ${quiz.score.toStringAsFixed(2)}',
                                                        style: TextStyle(fontFamily: 'Montserrat', color: colorApto, fontWeight: FontWeight.bold),
                                                      ),
                                                      Text(
                                                        'Fecha: ${DateFormat.yMd('es_ES').add_jm().format(quiz.timestamp)}',
                                                        style: const TextStyle(
                                                          fontFamily: 'Inter',
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.end,
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment: CrossAxisAlignment.end,
                                                        children: [
                                                          Text(
                                                            'Aciertos: ${quiz.correctAnswers}',
                                                            style: const TextStyle(fontFamily: 'Montserrat', color: Color(0xFF4CAF50)),
                                                          ),
                                                          Text(
                                                            'Errores: ${quiz.incorrectAnswers}',
                                                            style: const TextStyle(fontFamily: 'Montserrat', color: Color(0xFF9E2A2B)),
                                                          ),
                                                        ],
                                                      ),
                                                      Text(
                                                        'No contestadas: ${quiz.unansweredQuestions}',
                                                        style: TextStyle(fontFamily: 'Montserrat', color: Theme.of(context).colorScheme.onSurface.withAlpha(128)),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ));
  }
}