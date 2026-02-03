import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:examen_test/models/models.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:examen_test/screens/quiz_screen.dart';

class DifficultySelectionScreen extends StatefulWidget {
  final User user;
  final Category category;

  const DifficultySelectionScreen({super.key, required this.category, required this.user});

  @override
  _DifficultySelectionScreenState createState() => _DifficultySelectionScreenState();
}

class _DifficultySelectionScreenState extends State<DifficultySelectionScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;

  void _startQuiz() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final questions = await _firestoreService.getRandomQuestions(
        category: widget.category.name,
        limit: 20,
      );

      if (questions.isEmpty) {
        // Show a dialog if no questions are found
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Sin preguntas'),
            content: Text('No se encontraron preguntas para el nivel "${widget.category.name}".'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        // Navigate to the quiz screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => QuizScreen(
              user: widget.user,
              questions: questions,
              category: widget.category, // Pass the category object
              timeLimit: 20, // Default time limit for difficulty selection
            ),
          ),
        );
      }
    } catch (e) {
      // Handle potential errors
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: const Text('Ocurrió un error al cargar las preguntas.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '¿Listo para empezar?',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(200, 60),
                      textStyle: const TextStyle(fontSize: 20),
                    ),
                    onPressed: _startQuiz,
                    child: const Text('Empezar Quiz'),
                  ),
                ],
              ),
            ),
    );
  }
}
