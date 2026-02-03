import 'package:examen_test/models/question.dart';


class QuizService {
  static int calculateScore(List<Question> questions, List<int?> userAnswers) {
    int correctAnswers = 0;
    for (int i = 0; i < questions.length; i++) {
      if (userAnswers[i] == questions[i].correctAnswerIndex) {
        correctAnswers++;
      }
    }
    return correctAnswers;
  }

  static double calculatePercentage(int correct, int total) {
    return (correct / total) * 100;
  }

  static String getResultMessage(double percentage) {
    if (percentage >= 80) return '¡Excelente trabajo!';
    if (percentage >= 60) return '¡Buen trabajo!';
    return 'Puedes mejorar';
  }
}
