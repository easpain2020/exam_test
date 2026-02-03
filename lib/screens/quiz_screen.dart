import 'package:examen_test/models/models.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/result_progress_indicator.dart';
import '../widgets/progress_indicator.dart';
import 'result_screen.dart';
import '../utils/no_animation_page_route.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'dart:async';


class QuizScreen extends StatefulWidget {
  final User user;
  final List<Question> questions;
  final Category? category;
  final int? timeLimit;
  final bool isReviewMode;
  final bool showCorrectAnswer;
  final List<int?>? initialUserAnswers;
  final int? examId;
  final bool isFavorite;
  final int initialQuestionIndex;
  final bool isOfficialExam;

  const QuizScreen({
    super.key,
    required this.user,
    required this.questions,
    this.category,
    this.timeLimit,
    this.isReviewMode = false,
    this.showCorrectAnswer = false,
    this.initialUserAnswers,
    this.examId,
    this.isFavorite = false,
    this.initialQuestionIndex = 0,
    this.isOfficialExam = false,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  late int currentQuestionIndex;
  late List<int?> userAnswers;
  final FirestoreService _firestoreService = FirestoreService();
  final Map<int, bool> _expandedStates = {};

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  Timer? _timer;
  int _elapsedTime = 0;

  // State for favorite questions
  late Stream<List<String>> _favoriteQuestionIdsStream;
  List<String> _favoriteQuestionIds = [];

  TextSpan _buildFormattedText(String text, TextStyle? baseStyle) {
    if (text.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }

    final List<TextSpan> spans = [];
    final RegExp exp = RegExp(r'\*\*(.*?)\*\*');
    int lastMatchEnd = 0;

    for (final Match m in exp.allMatches(text)) {
      if (m.start > lastMatchEnd) {
        spans.add(TextSpan(text: text.substring(lastMatchEnd, m.start), style: baseStyle));
      }
      spans.add(
        TextSpan(
          text: m.group(1), // The content inside ** **
          style: baseStyle?.copyWith(fontWeight: FontWeight.bold) ??
              const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
      lastMatchEnd = m.end;
    }

    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastMatchEnd), style: baseStyle));
    }

    return TextSpan(children: spans);
  }

  @override
  void initState() {
    super.initState();
    currentQuestionIndex = widget.initialQuestionIndex;
    userAnswers =
        widget.initialUserAnswers ??
        List<int?>.filled(widget.questions.length, null);

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();

    if (widget.timeLimit != null && !widget.isReviewMode) {
      _startTimer();
    }

    // Initialize favorite questions stream
    _favoriteQuestionIdsStream = _firestoreService.getFavoriteQuestionIds(widget.user.uid);
    _favoriteQuestionIdsStream.listen((ids) {
      if (mounted) {
        setState(() {
          _favoriteQuestionIds = ids;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_elapsedTime < widget.timeLimit! * 60) {
        setState(() {
          _elapsedTime++;
        });
      } else {
        _timer?.cancel();
        _finishQuiz();
      }
    });
  }

  String _formatTime(int totalSeconds) {
    final duration = Duration(seconds: totalSeconds);
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _selectAnswer(int index) {
    if (widget.isReviewMode) return;
    setState(() {
      userAnswers[currentQuestionIndex] = index;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < widget.questions.length - 1) {
      _fadeController.reverse().then((_) {
        setState(() {
          currentQuestionIndex++;
        });
        _fadeController.forward();
      });
    } else {
       if (!widget.isReviewMode) {
        _showFinishDialog();
      }
    }
  }

  void _previousQuestion() {
    if (currentQuestionIndex > 0) {
      _fadeController.reverse().then((_) {
        setState(() {
          currentQuestionIndex--;
        });
        _fadeController.forward();
      });
    }
  }

  void _goToQuestion(int questionIndex) {
    if (questionIndex >= 0 && questionIndex < widget.questions.length) {
      _fadeController.reverse().then((_) {
        setState(() {
          currentQuestionIndex = questionIndex;
        });
        _fadeController.forward();
      });
    }
  }

  Future<void> _finishQuiz() async {
    _timer?.cancel();

    int correctAnswers = 0;
    for (int i = 0; i < widget.questions.length; i++) {
      if (userAnswers[i] == widget.questions[i].correctAnswerIndex) {
        correctAnswers++;
      }
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        NoAnimationPageRoute(
          builder: (context) => ResultScreen(
            user: widget.user,
            category:
                widget.category ??
                Category(
                  id: 'favoritos',
                  name: 'Favoritos',
                  description: 'Preguntas favoritas',
                  image: '',
                ),
            questions: widget.questions,
            correctAnswers: correctAnswers,
            totalQuestions: widget.questions.length,
            userAnswers: userAnswers,
            timeLimit: widget.timeLimit ?? 0,
            isOfficialExam: widget.isOfficialExam,
          ),
        ),
      );
    }
  }

  void _showFinishDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF8F9FA), // Color de fondo
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15), // Bordes redondeados
        ),
        title: Text(
          '¿Deseas Finalizar?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        content: Text(
          'Las preguntas no respondidas contarán como incorrectas.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancelar',
              style: TextStyle(
                fontFamily: 'Montserrat',
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _finishQuiz();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Finalizar',
              style: TextStyle(
                fontFamily: 'Montserrat',
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFavorite() async {
    if (widget.questions.isEmpty || currentQuestionIndex >= widget.questions.length) {
      return;
    }
    final questionId = widget.questions[currentQuestionIndex].id;

    final isFavorite = _favoriteQuestionIds.contains(questionId);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      if (isFavorite) {
        await _firestoreService.removeFavoriteQuestion(widget.user.uid, questionId);
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Pregunta eliminada de favoritos.'), duration: Duration(seconds: 1)),
        );
      } else {
        await _firestoreService.addFavoriteQuestion(widget.user.uid, questionId);
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Pregunta guardada en favoritos.'), duration: Duration(seconds: 1)),
        );
      }
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _showQuizMenu() {
    final isCurrentQuestionFavorite = widget.questions.isNotEmpty &&
        _favoriteQuestionIds.contains(widget.questions[currentQuestionIndex].id);

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Wrap(
          children: <Widget>[
            ListTile(
              leading: Icon(isCurrentQuestionFavorite ? Icons.star : Icons.star_border),
              title: Text(isCurrentQuestionFavorite ? 'Quitar de Favoritos' : 'Guardar Favorita'),
              onTap: () {
                Navigator.pop(context); // Close the bottom sheet
                _toggleFavorite();
              },
            ),
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Salir del examen sin terminar'),
              onTap: () {
                Navigator.pop(context); // Close the bottom sheet
                _showFinishDialog();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Image.asset('assets/logo_claro.png', height: 40),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
        body: const Center(child: Text('No hay preguntas disponibles.')),
      );
    }
    final question = widget.questions[currentQuestionIndex];
    final isLastQuestion = currentQuestionIndex == widget.questions.length - 1;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Image.asset('assets/logo_claro.png', height: 40),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0.0,
      ),
      body: Container(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
        child: Column(
          children: [
            if (widget.isReviewMode)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: ResultProgressIndicator(
                  totalQuestions: widget.questions.length,
                  userAnswers: userAnswers,
                  questions: widget.questions,
                  onQuestionTap: _goToQuestion,
                  currentQuestionIndex: currentQuestionIndex,
                  isQuizScreenReviewMode: widget.isReviewMode,
                ),
              )
            else if (!widget.showCorrectAnswer)
              Center(
                child: QuizProgressIndicator(
                  currentQuestion: currentQuestionIndex,
                  totalQuestions: widget.questions.length,
                  userAnswers: userAnswers,
                  color: Color.lerp(
                    Theme.of(context).colorScheme.primary,
                    Colors.white,
                    0.2,
                  )!,
                  onQuestionTap: _goToQuestion,
                ),
              ),
            if (!widget.isReviewMode &&
                !widget.showCorrectAnswer &&
                widget.timeLimit != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Center(
                  child: Builder(
                    builder: (context) {
                      final remainingTime =
                          widget.timeLimit! * 60 - _elapsedTime;
                      final timeColor = remainingTime < 120
                          ? Colors.red
                          : Colors.white;
                      return Text(
                        '${_formatTime(_elapsedTime)} / ${_formatTime(widget.timeLimit! * 60)}',
                        style: TextStyle(
                          color: timeColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
              ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  widget.category?.name ?? 'Pregunta Favorita',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onHorizontalDragEnd: (DragEndDetails details) {
                  if (details.primaryVelocity! > 0) {
                    _previousQuestion();
                  } else if (details.primaryVelocity! < 0) {
                    _nextQuestion();
                  }
                },
                child: Container(
                  margin: EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              'Pregunta ${currentQuestionIndex + 1}',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            question.question,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                          SizedBox(height: 30),
                          Expanded(
                            child: ListView.builder(
                              itemCount: question.options.length,
                              itemBuilder: (context, index) {
                                final isSelected =
                                    userAnswers[currentQuestionIndex] == index;
                                final isCorrect =
                                    question.correctAnswerIndex == index;

                                Color borderColor;
                                Color backgroundColor = Colors.white;
                                Color circleColor;
                                Color iconColor = Colors.white;
                                IconData? iconData;

                                final inReview =
                                    widget.isReviewMode ||
                                    widget.showCorrectAnswer;

                                if (inReview) {
                                  if ((isSelected && isCorrect) || isCorrect) {
                                    borderColor = const Color(0xFF4CAF50);
                                    backgroundColor = const Color(
                                      0xFF4CAF50,
                                    ).withAlpha(26);
                                    circleColor = const Color(0xFF4CAF50);
                                    iconData = Icons.check;
                                  } else if (isSelected && !isCorrect) {
                                    borderColor = const Color(0xFF9E2A2B);
                                    backgroundColor = const Color(
                                      0xFF9E2A2B,
                                    ).withAlpha(26);
                                    circleColor = const Color(0xFF9E2A2B);
                                    iconData = Icons.close;
                                  } else {
                                    borderColor = const Color(0xFFE0E1DD);
                                    circleColor = Colors.grey.shade400;
                                  }
                                } else {
                                  if (isSelected) {
                                    final primaryColor = Theme.of(
                                      context,
                                    ).colorScheme.primary;
                                    borderColor = primaryColor;
                                    backgroundColor = primaryColor.withAlpha(
                                      25,
                                    );
                                    circleColor = primaryColor;
                                    iconData = Icons.check;
                                  } else {
                                    borderColor = const Color(0xFFE0E1DD);
                                    circleColor = Colors.grey.shade400;
                                  }
                                }

                                final bool isExpanded =
                                    _expandedStates[currentQuestionIndex] ??
                                    false;

                                return Container(
                                  margin: EdgeInsets.only(bottom: 15),
                                  child: Column(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          if (inReview && isCorrect) {
                                            setState(() {
                                              _expandedStates[currentQuestionIndex] =
                                                  !isExpanded;
                                            });
                                          } else {
                                            _selectAnswer(index);
                                          }
                                        },
                                        borderRadius: BorderRadius.circular(15),
                                        child: Container(
                                          padding: EdgeInsets.all(20),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                            border: Border.all(
                                              color: borderColor,
                                              width: 1,
                                            ),
                                            color: backgroundColor,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 30,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: circleColor,
                                                    width: 2,
                                                  ),
                                                  color:
                                                      isSelected ||
                                                          (inReview &&
                                                              isCorrect)
                                                      ? circleColor
                                                      : Colors.transparent,
                                                ),
                                                child: iconData != null
                                                    ? Icon(
                                                        iconData,
                                                        color: iconColor,
                                                        size: 18,
                                                      )
                                                    : null,
                                              ),
                                              SizedBox(width: 15),
                                              Expanded(
                                                child: Text(
                                                  question.options[index],
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 16,
                                                    color: Colors.grey[800],
                                                    fontWeight: isSelected
                                                        ? FontWeight.w600
                                                        : FontWeight.normal,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (inReview && isCorrect && isExpanded)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 10,
                                            left: 15,
                                            right: 15,
                                          ),
                                          child: RichText(
                                            text: _buildFormattedText(
                                              question.explicacion,
                                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                    fontFamily: 'Inter',
                                                    fontSize: 14,
                                                    color: Colors.grey[600],
                                                  ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Previous Button
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: currentQuestionIndex == 0 ? null : _previousQuestion,
              tooltip: 'Anterior',
            ),

            // Favorite/Menu or Exit Button
            if (widget.isReviewMode)
              IconButton(
                icon: const Icon(Icons.exit_to_app),
                tooltip: 'Salir',
                onPressed: () => Navigator.of(context).pop(),
              )
            else
              IconButton(
                icon: const Icon(Icons.menu),
                tooltip: 'Menú',
                onPressed: _showQuizMenu,
              ),

            // Next / Finish Button
            if (isLastQuestion && !widget.isReviewMode)
              ElevatedButton.icon(
                icon: const Icon(Icons.done),
                label: const Text('Finalizar'),
                onPressed: _showFinishDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              )
            else
              IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: _nextQuestion,
                tooltip: 'Siguiente',
              ),
          ],
        ),
      ),
    );
  }
}
