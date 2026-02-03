import 'package:examen_test/models/models.dart';
import 'package:flutter/material.dart';

class ResultProgressIndicator extends StatelessWidget {
  final int totalQuestions;
  final List<int?> userAnswers;
  final List<Question> questions;
  final Function(int) onQuestionTap;
  final int? currentQuestionIndex; // Nuevo parámetro opcional
  final bool isQuizScreenReviewMode; // Nuevo parámetro

  const ResultProgressIndicator({
    super.key,
    required this.totalQuestions,
    required this.userAnswers,
    required this.questions,
    required this.onQuestionTap,
    this.currentQuestionIndex, // Añadido al constructor
    this.isQuizScreenReviewMode = false, // Valor por defecto
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [_buildQuestionGrid(), SizedBox(height: 8), _buildLegend()],
      ),
    );
  }

  Widget _buildQuestionGrid() {
    return Center(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(totalQuestions, (index) {
          return _buildQuestionSquare(index);
        }),
      ),
    );
  }

  Widget _buildQuestionSquare(int questionIndex) {
    final userAnswer = userAnswers[questionIndex];
    final isAnswered = userAnswer != null;
    bool isCorrect = false;
    if (isAnswered) {
      isCorrect = userAnswer == questions[questionIndex].correctAnswerIndex;
    }

    Color backgroundColor;
    Color borderColor;
    Color textColor;

    // Lógica para determinar el color del cuadro
    if (!isAnswered) {
      backgroundColor = Colors.grey.shade200;
      borderColor = Colors.grey.shade400;
      textColor = Colors.grey.shade700;
    } else if (isCorrect) {
      backgroundColor = const Color(0xFF4CAF50);
      borderColor = const Color(0xFF4CAF50);
      textColor = Colors.white;
    } else {
      backgroundColor = const Color(0xFF9E2A2B);
      borderColor = const Color(0xFF9E2A2B);
      textColor = Colors.white;
    }

    // Resaltar la pregunta actual si el índice coincide
    final bool isCurrent = currentQuestionIndex == questionIndex;
    if (isCurrent) {
      borderColor = Colors.white; // Un color de borde distintivo
    }

    return GestureDetector(
      onTap: () => onQuestionTap(questionIndex),
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(
            color: borderColor,
            width: isCurrent
                ? 3.0
                : 2.0, // Borde más grueso para la pregunta actual
          ),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Center(
          child: Text(
            '${questionIndex + 1}',
            style: TextStyle(
              color: textColor,
              fontSize: 10,
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    final legendTextColor = isQuizScreenReviewMode ? Colors.white : Colors.black87;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(
          color: const Color(0xFF4CAF50),
          borderColor: const Color(0xFF4CAF50),
          textColor: legendTextColor,
          label: 'Correcta',
        ),
        SizedBox(width: 16),
        _buildLegendItem(
          color: const Color(0xFF9E2A2B),
          borderColor: const Color(0xFF9E2A2B),
          textColor: legendTextColor,
          label: 'Incorrecta',
        ),
        SizedBox(width: 16),
        _buildLegendItem(
          color: Colors.grey.shade200,
          borderColor: Colors.grey.shade400,
          textColor: legendTextColor,
          label: 'No contestada',
        ),
      ],
    );
  }

  Widget _buildLegendItem({
    required Color color,
    Color? borderColor,
    required Color textColor,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            border: borderColor != null
                ? Border.all(color: borderColor, width: 1.5)
                : null,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 4),
        Text(label, style: TextStyle(color: textColor, fontSize: 12)),
      ],
    );
  }
}
