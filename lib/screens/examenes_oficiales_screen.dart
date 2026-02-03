import 'package:examen_test/models/category.dart';
import 'package:examen_test/screens/quiz_screen.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:examen_test/widgets/bottom_navigation_bar.dart';
import 'package:examen_test/widgets/exam_start_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:examen_test/models/official_exam.dart';

class ExamenesOficialesScreen extends StatefulWidget {
  const ExamenesOficialesScreen({super.key, required this.user});
  final User user;

  @override
  State<ExamenesOficialesScreen> createState() =>
      _ExamenesOficialesScreenState();
}

class _ExamenesOficialesScreenState extends State<ExamenesOficialesScreen> {
  int _selectedIndex = 1;
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = true;
  Map<int, List<OfficialExam>> _groupedExams = {};
  int? _expandedYear;
  final Map<int, ExpansibleController> _controllers = {};

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _fetchOfficialExams();
  }

  Future<void> _fetchOfficialExams() async {
    final exams = await _firestoreService.getOfficialExams();
    final grouped = <int, List<OfficialExam>>{};
    _controllers.clear();
    for (var exam in exams) {
      if (!grouped.containsKey(exam.year)) {
        grouped[exam.year] = [];
        _controllers[exam.year] = ExpansibleController();
      }
      grouped[exam.year]!.add(exam);
    }
    if (mounted) {
      setState(() {
        _groupedExams = grouped;
        _isLoading = false;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showStartExamDialog(OfficialExam exam) {
    // This is a temporary Category object for the dialog.
    // The question count is not known yet.
    final tempCategory = Category(
      id: exam.id,
      name: exam.examName ?? exam.title,
      questionCount: 0, // Placeholder
      timeLimitMinutes: 25,
    );

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        // Renamed context to dialogContext for clarity
        return ExamStartDialog(
          category: tempCategory,
          onAccept: (int selectedTime) async {
            // Use the dialog's context to close it
            Navigator.of(dialogContext).pop();

            // Fetch the questions for the selected official exam
            final questions = await _firestoreService.getQuestionsForExam(
              exam.id,
            );

            // After an async operation, check if the widget is still mounted
            if (!mounted) return;

            // Now create the real Category object with the correct question count
            final category = Category(
              id: exam.id,
              name: exam.examName ?? exam.title,
              questionCount: questions.length,
              timeLimitMinutes: 25,
            );

            // Use the screen's original context to push the new screen
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => QuizScreen(
                  user: widget.user,
                  questions: questions,
                  category: category,
                  timeLimit: selectedTime,
                  isOfficialExam: true,
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final years = _groupedExams.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      appBar: AppBar(
        title: Image.asset('assets/logo_claro.png', height: 40),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        scrolledUnderElevation: 0.0,
      ),
      body: Container(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  // Remove the top margin here as the title now provides separation
                  // margin: EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          16.0,
                          24.0,
                          16.0,
                          0.0,
                        ),
                        child: Container(
                          width: double.infinity,
                          color: const Color(0xFFF1F2F6),
                          padding: const EdgeInsets.symmetric(
                            vertical: 8.0,
                            horizontal: 8.0,
                          ),
                          child: Text(
                            'Examenes oficiales Guardia Civil',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _isLoading
                            ? Center(child: CircularProgressIndicator())
                            : ListView.builder(
                                padding: EdgeInsets.all(20),
                                itemCount: years.length,
                                itemBuilder: (context, index) {
                                  final year = years[index];
                                  final exams = _groupedExams[year]!;
                                  return Container(
                                    margin: EdgeInsets.only(bottom: 15),
                                    child: Card(
                                      elevation: 5,
                                      color: const Color(0xFFF8F9FA),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: ExpansionTile(
                                        controller: _controllers[year],
                                        onExpansionChanged: (isExpanded) {
                                          setState(() {
                                            if (isExpanded) {
                                              // A tile is expanded, so collapse the previous one
                                              if (_expandedYear != null &&
                                                  _expandedYear != year) {
                                                _controllers[_expandedYear!]
                                                    ?.collapse();
                                              }
                                              _expandedYear = year;
                                            } else {
                                              // A tile is collapsed
                                              if (_expandedYear == year) {
                                                _expandedYear = null;
                                              }
                                            }
                                          });
                                        },
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                        collapsedShape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                        title: Text(
                                          'Año $year',
                                          style: TextStyle(
                                            fontFamily: 'Montserrat',
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          ),
                                        ),
                                        leading: Container(
                                          width: 50,
                                          height: 50,
                                          padding: const EdgeInsets.all(10.0),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F2F6),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: Image.asset(
                                            'assets/flag.png', // Generic image
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        children: exams.map((exam) {
                                          return ListTile(
                                            leading: Icon(
                                              Icons.assignment,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                            ),
                                            title: Text(
                                              exam.examName ?? exam.title,
                                              style: TextStyle(
                                                fontFamily: 'Montserrat',
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                              ),
                                            ),
                                            onTap: () =>
                                                _showStartExamDialog(exam),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ], // Cierre de la lista children para Column (línea 190)
                  ), // Cierre de Column (línea 189)
                ), // Cierre de Container (línea 191)
              ),
            ], // Cierre de la lista children para el Column principal (línea 188)
          ), // Cierre del Column principal (línea 187)
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
        user: widget.user,
      ),
    );
  }
}
