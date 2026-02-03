import 'package:flutter/material.dart';

class QuizProgressIndicator extends StatelessWidget {
  final int currentQuestion;
  final int totalQuestions;
  final List<int?> userAnswers;
  final Color color;
  final Function(int) onQuestionTap; // Nueva función para manejar taps

  const QuizProgressIndicator({
    super.key,
    required this.currentQuestion,
    required this.totalQuestions,
    required this.userAnswers,
    required this.color,
    required this.onQuestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Título del progreso
          Text(
            'Pregunta ${currentQuestion + 1} de $totalQuestions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),

          // Grid de cuadrados con números
          _buildQuestionGrid(),

          SizedBox(height: 8),

          // Leyenda de estados
          _buildLegend(),
        ],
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
    bool isAnswered = userAnswers[questionIndex] != null;
    bool isCurrent = questionIndex == currentQuestion;

    Color backgroundColor;
    Color borderColor;
    Color textColor;

    if (isCurrent) {
      // Pregunta actual
      backgroundColor = color;
      borderColor = color;
      textColor = color.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    } else if (isAnswered) {
      // Pregunta respondida
      backgroundColor = const Color(0xFF84A09C);
      borderColor = const Color(0xFF84A09C);
      textColor = Colors.white;
    } else {
      // Pregunta sin responder
      backgroundColor = Colors.white;
      borderColor = Colors.grey.shade300;
      textColor = Colors.grey.shade600;
    }

    return GestureDetector(
      onTap: () => onQuestionTap(questionIndex),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: borderColor, width: 2),
          borderRadius: BorderRadius.circular(5),
          boxShadow: isCurrent
              ? [
                  BoxShadow(
                    color: color.withAlpha(77),
                    spreadRadius: 2,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(
          color: color,
          textColor: Colors.white,
          label: 'Actual',
        ),
        SizedBox(width: 16),
        _buildLegendItem(
          color: const Color(0xFF84A09C),
          borderColor: const Color(0xFF84A09C),
          textColor: Colors.white,
          label: 'Respondida',
        ),
        SizedBox(width: 16),
        _buildLegendItem(
          color: Colors.white,
          borderColor: Colors.grey.shade300,
          textColor: Colors.grey.shade600,
          label: 'Pendiente',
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
        Text(label, style: TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}
