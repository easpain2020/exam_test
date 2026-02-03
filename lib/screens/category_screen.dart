import 'package:examen_test/widgets/bottom_navigation_bar.dart';
import 'package:examen_test/models/models.dart';
import 'package:examen_test/screens/login_screen.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utils/no_animation_page_route.dart';
import 'quiz_screen.dart';
import '../widgets/exam_start_dialog.dart';
import 'examenes_oficiales_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.user});
  final User user;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  int _selectedIndex = 1;
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<Category>> _allCategoriesFuture;

  @override
  void initState() {
    super.initState();
    _allCategoriesFuture = _loadAllCategories();
  }

  Future<List<Category>> _loadAllCategories() async {
    // Fetch dynamic categories from Firestore
    final firestoreCategories = await _firestoreService.getCategories();

    // Create static categories
    final mixedCategory = Category(
      id: 'mixto',
      name: 'Examen Mixto',
      description: 'Mezcla de todos los niveles',
      image: 'assets/flag.png',
    );

    final officialCategory = Category(
      id: 'oficiales',
      name: 'Examenes Oficiales',
      description: 'Examenes Oficiales Guardia Civil',
      image: 'assets/flag.png',
    );

    // Return combined list
    return [...firestoreCategories, mixedCategory, officialCategory];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _handleCategoryTap(Category category) {
    if (category.id == 'oficiales') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExamenesOficialesScreen(user: widget.user),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (dialogContext) => ExamStartDialog(
          category: category,
          onAccept: (selectedTime) async {
            // Close the start dialog
            Navigator.pop(dialogContext);

            // Show loading indicator
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) =>
                  const Center(child: CircularProgressIndicator()),
            );

            try {
              List<Question> questions;
              if (category.id == 'mixto') {
                questions = await _firestoreService
                    .getRandomQuestionsAcrossAllCategories(limit: 20);
              } else {
                questions = await _firestoreService
                    .getRandomQuestionsForCategory(
                      categoryName: category.name,
                      limit: 20,
                    );
              }

              // Dismiss loading indicator
              if (mounted) Navigator.pop(context);

              if (questions.isEmpty) {
                if (mounted) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Sin preguntas'),
                      content: Text(
                        'No se encontraron preguntas para ${category.name}.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                }
              } else {
                if (mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizScreen(
                        user: widget.user,
                        questions: questions,
                        category: category,
                        timeLimit: selectedTime,
                      ),
                    ),
                  );
                }
              }
            } catch (e) {
              if (mounted) {
                Navigator.pop(context); // Dismiss loading indicator on error
              }
              if (mounted) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Error'),
                    content: Text(
                      'Ocurrió un error al cargar las preguntas: $e',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              }
            }
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  child: FutureBuilder<List<Category>>(
                    future: _allCategoriesFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text('No se encontraron categorías.'),
                        );
                      }

                      final allCategories = snapshot.data!;
                      return ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: allCategories.length,
                        itemBuilder: (context, index) {
                          final category = allCategories[index];
                          return _buildCategoryCard(category);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
        user: widget.user,
      ),
    );
  }

  Widget _buildCategoryCard(Category category) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Card(
        elevation: 5,
        color: const Color(0xFFF8F9FA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => _handleCategoryTap(category),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F2F6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.asset(
                    category.image, // Use image from category object
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 0),
                      Text(
                        category.description,
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Theme.of(context).colorScheme.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
