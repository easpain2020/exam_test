import 'package:examen_test/models/models.dart';
import 'package:examen_test/screens/category_screen.dart';
import 'package:examen_test/screens/home_screen.dart';
import 'package:examen_test/screens/login_screen.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'quiz_screen.dart'; // Import QuizResult
// Import UserManager
import 'package:examen_test/utils/no_animation_page_route.dart';
import '../widgets/result_progress_indicator.dart';
import 'package:intl/intl.dart';

class ResultScreen extends StatefulWidget {
  final User user;
  final Category category;
  final List<Question> questions;
  final int correctAnswers;
  final int totalQuestions;
  final List<int?> userAnswers;
  final int timeLimit; // New parameter
  final bool isOfficialExam;

  const ResultScreen({
    super.key,
    required this.user,
    required this.category,
    required this.questions,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.userAnswers,
    required this.timeLimit, // Make it required
    this.isOfficialExam = false,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isSavingFavorite = false;
  bool _hasBeenFavorited = false;
  bool _hasResultBeenSaved = false; // Flag to ensure save only happens once

  @override
  void initState() {
    super.initState();
    // Save the quiz result only once when the screen initializes
    _saveResult();
  }

  void _saveResult() {
    if (_hasResultBeenSaved) return; // Don't save if already saved

    final unansweredQuestions = widget.userAnswers
        .where((a) => a == null)
        .length;
    final incorrectAnswers =
        widget.totalQuestions - widget.correctAnswers - unansweredQuestions;
    final double score = widget.correctAnswers - (incorrectAnswers / 3.0);

    _firestoreService.saveQuizResult(
      widget.user.uid,
      QuizResult(
        category: widget.category,
        questions: widget.questions,
        score: score,
        correctAnswers: widget.correctAnswers,
        incorrectAnswers: incorrectAnswers,
        unansweredQuestions: unansweredQuestions,
        timestamp: DateTime.now(),
        isOfficialExam: widget.isOfficialExam,
      ),
    );
    // Set the flag to true after saving
    setState(() {
      _hasResultBeenSaved = true;
    });
  }

  void _saveFavorite() async {
    if (_isSavingFavorite || _hasBeenFavorited) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _hasBeenFavorited
                ? 'Este resultado ya está en tus favoritos.'
                : 'Guardando...',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() {
      _isSavingFavorite = true;
    });

    try {
      final unansweredQuestions = widget.userAnswers
          .where((a) => a == null)
          .length;
      final incorrectAnswers =
          widget.totalQuestions - widget.correctAnswers - unansweredQuestions;
      final double score = widget.correctAnswers - (incorrectAnswers / 3.0);

      final quizData = {
        'name':
            '${widget.category.name} - ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
        'category': widget.category.name,
        'difficulty': widget.questions.first.nivel,
        'questionIds': widget.questions
            .map((q) => q.id)
            .whereType<String>()
            .toList(),
        'score': score,
        'correctAnswers': widget.correctAnswers,
        'totalQuestions': widget.totalQuestions,
        'timestamp': DateTime.now(),
      };

      await _firestoreService.addFavoriteQuiz(widget.user.uid, quizData);

      setState(() {
        _hasBeenFavorited = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resultado guardado en favoritos.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isSavingFavorite = false;
      });
    }
  }

  // Función para manejar la navegación del bottom navigation bar
  void _onBottomNavTap(int index, BuildContext context) {
    if (index == 0) {
      // Ir a Inicio
      Navigator.pushReplacement(
        context,
        NoAnimationPageRoute(
          builder: (context) => HomeScreen(user: widget.user),
        ),
      );
    } else if (index == 1) {
      // Ir a Examenes (CategoryScreen)
      Navigator.pushReplacement(
        context,
        NoAnimationPageRoute(
          builder: (context) => CategoryScreen(user: widget.user),
        ),
      );
    } else if (index == 2) {
      // Reintentar el mismo examen
      Navigator.pushReplacement(
        context,
        NoAnimationPageRoute(
          builder: (context) => QuizScreen(
            category: widget.category,
            questions: widget.questions,
            user: widget.user,
            timeLimit: widget.timeLimit,
          ),
        ),
      );
    } else if (index == 3) {
      _saveFavorite();
    }
  }

  @override
  Widget build(BuildContext context) {
    final unansweredQuestions = widget.userAnswers
        .where((a) => a == null)
        .length;
    final incorrectAnswers =
        widget.totalQuestions - widget.correctAnswers - unansweredQuestions;

    // --- Fórmula de calificación ---
    // Nota = Aciertos - (Errores / 3)
    final double score = widget.correctAnswers - (incorrectAnswers / 3.0);

    Widget aptoWidget;
    Color aptoColor;

    if (widget.totalQuestions == 20) {
      final bool isApto = score >= 8;
      aptoColor = isApto ? const Color(0xFF4CAF50) : const Color(0xFF9E2A2B);
      aptoWidget = Text(
        isApto ? 'APTO' : 'NO APTO',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: aptoColor,
          fontFamily: 'Montserrat',
        ),
      );
    } else if (widget.totalQuestions == 100) {
      final bool isApto = score >= 40;
      aptoColor = isApto ? const Color(0xFF4CAF50) : const Color(0xFF9E2A2B);
      aptoWidget = Text(
        isApto ? 'APTO' : 'NO APTO',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: aptoColor,
          fontFamily: 'Montserrat',
        ),
      );
    } else {
      // General rule for other exams: 50% to pass
      final double passingScore = widget.totalQuestions * 0.5;
      final bool isApto = score >= passingScore;
      aptoColor = isApto ? const Color(0xFF4CAF50) : const Color(0xFF9E2A2B);
      aptoWidget = Text(
        isApto ? 'APTO' : 'NO APTO',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: aptoColor,
          fontFamily: 'Montserrat',
        ),
      );
    }

    // Find the first incorrect and unanswered questions
    int firstIncorrectIndex = -1;
    for (int i = 0; i < widget.userAnswers.length; i++) {
      final userAnswer = widget.userAnswers[i];
      if (userAnswer != null &&
          userAnswer != widget.questions[i].correctAnswerIndex) {
        firstIncorrectIndex = i;
        break;
      }
    }
    final int firstUnansweredIndex = widget.userAnswers.indexWhere(
      (a) => a == null,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      appBar: AppBar(
        title: Image.asset('assets/logo_claro.png', height: 40),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0.0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  NoAnimationPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                  (Route<dynamic> route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 10,
                          right: 30,
                          left: 30,
                          bottom: 5,
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            Text(
                              widget.category.description,
                              style: TextStyle(
                                fontSize: 18,
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Montserrat',
                              ),
                              textAlign: TextAlign.center,
                            ),
                            // SizedBox(height: 20),
                            ResultProgressIndicator(
                              totalQuestions: widget.totalQuestions,
                              userAnswers: widget.userAnswers,
                              questions: widget.questions,
                              onQuestionTap: (index) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => QuizScreen(
                                      user: widget.user,
                                      category: widget.category,
                                      questions: widget.questions,
                                      isReviewMode: true,
                                      initialQuestionIndex: index,
                                      initialUserAnswers: widget.userAnswers,
                                      timeLimit: widget.timeLimit,
                                    ),
                                  ),
                                );
                              },
                              isQuizScreenReviewMode: false,
                            ),
                            // SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                aptoWidget,
                                const SizedBox(width: 10),
                                // SizedBox(height: 10),
                                Text(
                                  '|',
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: aptoColor,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  score.toStringAsFixed(
                                    3,
                                  ), // Muestra 3 decimales
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: aptoColor,
                                    fontFamily: 'Montserrat',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surface.withAlpha(128),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '${widget.correctAnswers}',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF4CAF50),
                                        fontFamily: 'Montserrat',
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.check,
                                      color: Color(0xFF4CAF50),
                                      size: 22,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Correctas',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Montserrat',
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface.withAlpha(179),
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: firstIncorrectIndex != -1
                                  ? () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => QuizScreen(
                                            user: widget.user,
                                            category: widget.category,
                                            questions: widget.questions,
                                            isReviewMode: true,
                                            initialUserAnswers:
                                                widget.userAnswers,
                                            timeLimit: widget.timeLimit,
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        '$incorrectAnswers',
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF9E2A2B),
                                          fontFamily: 'Montserrat',
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      const Icon(
                                        Icons.close,
                                        color: Color(0xFF9E2A2B),
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Incorrectas',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Montserrat',
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withAlpha(179),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: firstUnansweredIndex != -1
                                  ? () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => QuizScreen(
                                            user: widget.user,
                                            category: widget.category,
                                            questions: widget.questions,
                                            isReviewMode: true,
                                            initialQuestionIndex:
                                                firstUnansweredIndex,
                                            initialUserAnswers:
                                                widget.userAnswers,
                                            timeLimit: widget.timeLimit,
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        '$unansweredQuestions',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Montserrat',
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withAlpha(128),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Icon(
                                        Icons.help_outline,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface.withAlpha(128),
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'N/C',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Montserrat',
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withAlpha(179),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Resumen de respuestas:',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Montserrat',
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface.withAlpha(204),
                                ),
                              ),
                              const SizedBox(height: 15),
                              Expanded(
                                child: ListView.builder(
                                  itemCount: widget.questions.length,
                                  itemBuilder: (context, index) {
                                    final question = widget.questions[index];
                                    final userAnswer =
                                        widget.userAnswers[index];
                                    final isAnswered = userAnswer != null;
                                    final isCorrect =
                                        isAnswered &&
                                        userAnswer ==
                                            question.correctAnswerIndex;

                                    return GestureDetector(
                                      onTap: isCorrect
                                          ? null
                                          : () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      QuizScreen(
                                                        user: widget.user,
                                                        category:
                                                            widget.category,
                                                        questions:
                                                            widget.questions,
                                                        isReviewMode: true,
                                                        initialQuestionIndex:
                                                            index,
                                                        initialUserAnswers:
                                                            widget.userAnswers,
                                                        timeLimit:
                                                            widget.timeLimit,
                                                      ),
                                                ),
                                              );
                                            },
                                      child: Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        padding: const EdgeInsets.all(15),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            width: 2,
                                            color: !isAnswered
                                                ? Colors.grey.shade400
                                                : isCorrect
                                                ? const Color(0xFF4CAF50)
                                                : const Color(
                                                    0xFF9E2A2B,
                                                  ).withAlpha(77),
                                          ),
                                          color: !isAnswered
                                              ? Colors.grey.shade200
                                              : isCorrect
                                              ? const Color(0x1A4CAF50)
                                              : const Color(0x1A9E2A2B),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: !isAnswered
                                                    ? Colors.grey.shade400
                                                    : isCorrect
                                                    ? const Color(0xFF4CAF50)
                                                    : const Color(0xFF9E2A2B),
                                              ),
                                              child: Icon(
                                                !isAnswered
                                                    ? Icons.remove
                                                    : isCorrect
                                                    ? Icons.check
                                                    : Icons.close,
                                                color: Colors.white,
                                                size: 18,
                                              ),
                                            ),
                                            const SizedBox(width: 15),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Pregunta ${index + 1}',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontFamily: 'Inter',
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurface
                                                          .withAlpha(179),
                                                    ),
                                                  ),
                                                  if (!isCorrect)
                                                    Text(
                                                      'Correcta: ${question.options[question.correctAnswerIndex]}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontFamily: 'Inter',
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurface
                                                            .withAlpha(153),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Espacio final limpio
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // BottomNavigationBar nativo
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0, // Por defecto no seleccionar ninguno específicamente
        onTap: (index) => _onBottomNavTap(index, context),
        selectedLabelStyle: const TextStyle(fontFamily: 'Montserrat'),
        unselectedLabelStyle: const TextStyle(fontFamily: 'Montserrat'),
        selectedItemColor: Colors.grey,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Examenes',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.refresh),
            label: 'Reintentar',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              _hasBeenFavorited ? Icons.favorite : Icons.favorite_border,
              color: _hasBeenFavorited
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            label: 'Favorito',
          ),
        ],
      ),
    );
  }
}
