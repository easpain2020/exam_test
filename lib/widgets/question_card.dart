import 'package:flutter/material.dart';
import 'package:examen_test/models/question.dart';

class QuestionCard extends StatefulWidget {
  final Question question;
  final int questionNumber;
  final int totalQuestions;
  final int? selectedAnswer;
  final bool showResult;
  final Function(int) onAnswerSelected;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final bool canGoNext;
  final bool canGoPrevious;

  const QuestionCard({
    super.key,
    required this.question,
    required this.questionNumber,
    required this.totalQuestions,
    required this.onAnswerSelected,
    this.selectedAnswer,
    this.showResult = false,
    this.onNext,
    this.onPrevious,
    this.canGoNext = true,
    this.canGoPrevious = true,
  });

  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.1, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          elevation: 12,
          shadowColor: Colors.black26,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.blue.shade50],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildQuestion(),
                  const SizedBox(height: 32),
                  _buildOptions(),
                  if (widget.showResult && widget.selectedAnswer != null) ...[
                    const SizedBox(height: 24),
                    _buildExplanation(),
                  ],
                  const SizedBox(height: 32),
                  _buildNavigationButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final progress = widget.questionNumber / widget.totalQuestions;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.indigo.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Pregunta ${widget.questionNumber}',
                style: TextStyle(
                  color: Colors.indigo.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            Text(
              '${widget.questionNumber} de ${widget.totalQuestions}',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(
              progress < 0.3
                  ? Colors.red.shade400
                  : progress < 0.7
                  ? Colors.orange.shade400
                  : Colors.green.shade400,
            ),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestion() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.indigo.shade200),
      ),
      child: Text(
        widget.question.question,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.indigo,
          height: 1.4,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildOptions() {
    return Column(
      children: widget.question.options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final isSelected = widget.selectedAnswer == index;
        final isCorrect = index == widget.question.correctAnswerIndex;

        Color? backgroundColor;
        Color? borderColor;
        Color textColor = Colors.black87;
        IconData? icon;

        if (widget.showResult && widget.selectedAnswer != null) {
          if (isCorrect) {
            backgroundColor = Colors.green.shade50;
            borderColor = Colors.green.shade400;
            textColor = Colors.green.shade700;
            icon = Icons.check_circle;
          } else if (isSelected && !isCorrect) {
            backgroundColor = Colors.red.shade50;
            borderColor = Colors.red.shade400;
            textColor = Colors.red.shade700;
            icon = Icons.cancel;
          } else {
            backgroundColor = Colors.grey.shade50;
            borderColor = Colors.grey.shade300;
            textColor = Colors.grey.shade600;
          }
        } else if (isSelected) {
          backgroundColor = Colors.indigo.shade50;
          borderColor = Colors.indigo.shade400;
          textColor = Colors.indigo.shade700;
        } else {
          backgroundColor = Colors.white;
          borderColor = Colors.grey.shade300;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: widget.showResult
                  ? null
                  : () => widget.onAnswerSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: borderColor,
                    width: isSelected || (widget.showResult && isCorrect)
                        ? 2
                        : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: borderColor.withValues(alpha: 0.2),
                        border: Border.all(color: borderColor),
                      ),
                      child: Center(
                        child: Text(
                          String.fromCharCode(65 + index), // A, B, C, D
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        option,
                        style: TextStyle(
                          fontSize: 16,
                          color: textColor,
                          fontWeight:
                              isSelected || (widget.showResult && isCorrect)
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (icon != null) ...[
                      const SizedBox(width: 12),
                      Icon(
                        icon,
                        color: isCorrect
                            ? Colors.green.shade600
                            : Colors.red.shade600,
                        size: 24,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExplanation() {
    final isCorrectAnswer =
        widget.selectedAnswer == widget.question.correctAnswerIndex;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isCorrectAnswer ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCorrectAnswer
              ? Colors.green.shade300
              : Colors.orange.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrectAnswer ? Icons.check_circle : Icons.info_outline,
                color: isCorrectAnswer
                    ? Colors.green.shade600
                    : Colors.orange.shade600,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                isCorrectAnswer ? '¡Correcto!' : 'Explicación',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isCorrectAnswer
                      ? Colors.green.shade700
                      : Colors.orange.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.question.explicacion,
            style: TextStyle(
              fontSize: 15,
              color: isCorrectAnswer
                  ? Colors.green.shade800
                  : Colors.orange.shade800,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Row(
      children: [
        if (widget.canGoPrevious)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: widget.onPrevious,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Anterior'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        if (widget.canGoPrevious && widget.canGoNext) const SizedBox(width: 16),
        if (widget.canGoNext)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: widget.selectedAnswer != null ? widget.onNext : null,
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                widget.questionNumber == widget.totalQuestions
                    ? 'Finalizar'
                    : 'Siguiente',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),
      ],
    );
  }
}
