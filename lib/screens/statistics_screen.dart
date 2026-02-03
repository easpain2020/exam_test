import 'package:examen_test/widgets/bottom_navigation_bar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:examen_test/services/firestore_service.dart';
import 'package:examen_test/models/quiz_result.dart';
import 'package:intl/intl.dart'; // Import for date formatting

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, required this.user});
  final User user;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _selectedIndex = 2;
  int _selectedStatsTabIndex = 0; // 0 for 'Por Nivel', 1 for 'Por mes'
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<QuizResult>> _quizResultsFuture;
  PageController? _pageControllerByLevel;
  PageController? _pageControllerByMonth;

  @override
  void initState() {
    super.initState();
    _quizResultsFuture = _firestoreService.getAllQuizResults(widget.user.uid);
    _pageControllerByLevel = PageController();
  }

  @override
  void dispose() {
    _pageControllerByLevel?.dispose();
    _pageControllerByMonth?.dispose();
    super.dispose();
  }

  // Helper function to determine if a quiz result is "apto" (passed)
  bool _isQuizResultApto(QuizResult result) {
    // Assuming 'questions' in QuizResult contains enough info to get total questions
    // This part might need adjustment if QuizResult doesn't store total questions
    // For now, let's assume result.questions.length is the total questions for that specific quiz
    final totalQuestions = result.questions.length;
    final score = result.score;

    if (totalQuestions == 20) {
      return score >= 8;
    } else if (totalQuestions == 100) {
      return score >= 40;
    } else {
      // General rule for other exams: 50% to pass
      return score >= totalQuestions * 0.5;
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Image.asset('assets/logo_claro.png', height: 40),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0.0,
      ),
      body: FutureBuilder<List<QuizResult>>(
        future: _quizResultsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('Error al cargar datos: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No has realizado ningún examen aún.'),
            );
          }

          final results = snapshot.data!;
          // Sort results by timestamp to display them chronologically on the chart
          results.sort((a, b) => a.timestamp.compareTo(b.timestamp));

          // Calculate apto and no apto counts
          int aptoCount = 0;
          int noAptoCount = 0;
          for (var result in results) {
            if (_isQuizResultApto(result)) {
              aptoCount++;
            } else {
              noAptoCount++;
            }
          }

          // Calculate total summary
          final totalExams = results.length;
          final averageScore =
              results.map((r) => r.score).reduce((a, b) => a + b) / totalExams;

          // Group by category
          final Map<String, List<QuizResult>> resultsByCategory = {};
          for (var result in results) {
            resultsByCategory
                .putIfAbsent(result.category.name, () => [])
                .add(result);
          }

          // Group by month
          final Map<String, List<QuizResult>> resultsByMonth = {};
          for (var result in results) {
            final monthYear = DateFormat(
              'MMMM yyyy',
              'es',
            ).format(result.timestamp); // Format to 'Mes Año'
            resultsByMonth.putIfAbsent(monthYear, () => []).add(result);
          }

          // Group scores for 'Por Nota' tab
          int lessThan8 = 0;
          int between8And15 = 0;
          int greaterThan15 = 0;
          for (var result in results) {
            if (result.score < 8) {
              lessThan8++;
            } else if (result.score >= 8 && result.score <= 15) {
              between8And15++;
            } else {
              greaterThan15++;
            }
          }

          // Create a robust, sorted list of months from the first result to now
          final List<DateTime> monthDates = [];
          if (results.isNotEmpty) {
            DateTime firstDate = results
                .map((r) => r.timestamp)
                .reduce((a, b) => a.isBefore(b) ? a : b);

            // Normalize to the first day of the month for iteration
            firstDate = DateTime(firstDate.year, firstDate.month);
            DateTime now = DateTime.now();
            now = DateTime(now.year, now.month);

            DateTime date = firstDate;
            while (date.isBefore(now) || date.isAtSameMomentAs(now)) {
              monthDates.add(date);
              // Move to the next month
              date = DateTime(date.year, date.month + 1);
            }
          } else {
            // If no results, just show the current month
            monthDates.add(DateTime(DateTime.now().year, DateTime.now().month));
          }

          // Convert to strings for the UI
          final sortedMonths = monthDates
              .map((d) => DateFormat('MMMM yyyy', 'es').format(d))
              .toList();

          // Find the index of the current month reliably using DateTime
          final now = DateTime.now();
          final currentMonthDate = DateTime(now.year, now.month);
          final initialPage = monthDates.indexOf(currentMonthDate);

          _pageControllerByMonth?.dispose();
          _pageControllerByMonth = PageController(
            // Use the calculated index, or fallback to the last page (current month)
            initialPage: initialPage > -1
                ? initialPage
                : sortedMonths.length - 1,
          );

          return Container(
            color: Theme.of(
              context,
            ).colorScheme.primary, // Background color for the top part
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(
                      top: 20,
                    ), // Margin from the app bar
                    decoration: const BoxDecoration(
                      color:
                          Colors.white, // Background color of the content area
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      child: ListView(
                        children: [
                          _buildSectionTitle('Resumen General'),
                          // General Summary Chart
                          _buildSummaryCard(
                            'Exámenes totales',
                            totalExams,
                            averageScore,
                            titleColor: Theme.of(context).colorScheme.primary,
                            cardBackgroundColor: Colors.white,
                            cardBorderColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            aptoCount: aptoCount,
                            noAptoCount: noAptoCount,
                            showPieChart: true,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 24.0,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedStatsTabIndex = 0;
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          _selectedStatsTabIndex == 0
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : const Color(0xFFF1F2F6),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(8),
                                          bottomLeft: Radius.circular(8),
                                        ),
                                        side: BorderSide(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                    child: Text(
                                      'Por Nivel',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: _selectedStatsTabIndex == 0
                                            ? Colors.white
                                            : Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedStatsTabIndex = 1;
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          _selectedStatsTabIndex == 1
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : const Color(0xFFF1F2F6),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.zero,
                                        side: BorderSide(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                    child: Text(
                                      'Por Mes',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: _selectedStatsTabIndex == 1
                                            ? Colors.white
                                            : Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedStatsTabIndex = 2;
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          _selectedStatsTabIndex == 2
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : const Color(0xFFF1F2F6),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: const BorderRadius.only(
                                          topRight: Radius.circular(8),
                                          bottomRight: Radius.circular(8),
                                        ),
                                        side: BorderSide(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                    child: Text(
                                      'Por Nota',
                                      style: TextStyle(
                                        fontFamily: 'Montserrat',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: _selectedStatsTabIndex == 2
                                            ? Colors.white
                                            : Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: _selectedStatsTabIndex == 2 ? 270 : 220,
                            child: PageView.builder(
                              key: _selectedStatsTabIndex == 1
                                  ? ValueKey(sortedMonths.length)
                                  : _selectedStatsTabIndex == 0
                                  ? const ValueKey('byLevel')
                                  : const ValueKey('byScore'),
                              controller: _selectedStatsTabIndex == 0
                                  ? _pageControllerByLevel
                                  : _selectedStatsTabIndex == 1
                                  ? _pageControllerByMonth
                                  : null,
                              itemCount: _selectedStatsTabIndex == 0
                                  ? resultsByCategory.length
                                  : _selectedStatsTabIndex == 1
                                  ? sortedMonths.length
                                  : 1,
                              itemBuilder: (context, index) {
                                if (_selectedStatsTabIndex == 0) {
                                  final desiredOrder = [
                                    'A2',
                                    'B1',
                                    'B2',
                                    'Mixto',
                                  ];
                                  final sortedEntries = resultsByCategory
                                      .entries
                                      .toList();
                                  sortedEntries.sort((a, b) {
                                    int indexA = desiredOrder.indexOf(a.key);
                                    int indexB = desiredOrder.indexOf(b.key);
                                    if (indexA == -1) {
                                      indexA = desiredOrder.length;
                                    }
                                    if (indexB == -1) {
                                      indexB = desiredOrder.length;
                                    }
                                    return indexA.compareTo(indexB);
                                  });

                                  final entry = sortedEntries.elementAt(index);
                                  final categoryName = entry.key;
                                  final categoryResults = entry.value;

                                  int categoryAptoCount = 0;
                                  int categoryNoAptoCount = 0;
                                  for (var result in categoryResults) {
                                    if (_isQuizResultApto(result)) {
                                      categoryAptoCount++;
                                    } else {
                                      categoryNoAptoCount++;
                                    }
                                  }

                                  final categoryAverageScore =
                                      categoryResults.isEmpty
                                      ? 0.0
                                      : categoryResults
                                                .map((r) => r.score)
                                                .reduce((a, b) => a + b) /
                                            categoryResults.length;
                                  return _buildSummaryCard(
                                    'Nivel $categoryName',
                                    categoryResults.length,
                                    categoryAverageScore,
                                    titleColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    cardBackgroundColor: Colors.white,
                                    cardBorderColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    aptoCount: categoryAptoCount,
                                    noAptoCount: categoryNoAptoCount,
                                    showPieChart: true,
                                  );
                                } else if (_selectedStatsTabIndex == 1) {
                                  final monthYear = sortedMonths[index];
                                  final monthResults =
                                      resultsByMonth[monthYear] ?? [];

                                  String capitalize(String s) =>
                                      s[0].toUpperCase() + s.substring(1);

                                  if (monthResults.isEmpty) {
                                    return _buildSummaryCard(
                                      capitalize(monthYear),
                                      0,
                                      0.0,
                                      titleColor: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      cardBackgroundColor: Colors.white,
                                      cardBorderColor: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      customMessage: 'Sin datos para este mes',
                                    );
                                  }

                                  int monthAptoCount = 0;
                                  int monthNoAptoCount = 0;
                                  for (var result in monthResults) {
                                    if (_isQuizResultApto(result)) {
                                      monthAptoCount++;
                                    } else {
                                      monthNoAptoCount++;
                                    }
                                  }

                                  final monthAverageScore = monthResults.isEmpty
                                      ? 0.0
                                      : monthResults
                                                .map((r) => r.score)
                                                .reduce((a, b) => a + b) /
                                            monthResults.length;
                                  return _buildSummaryCard(
                                    capitalize(monthYear),
                                    monthResults.length,
                                    monthAverageScore,
                                    titleColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    cardBackgroundColor: Colors.white,
                                    cardBorderColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    aptoCount: monthAptoCount,
                                    noAptoCount: monthNoAptoCount,
                                    showPieChart: true,
                                  );
                                } else {
                                  // This is the new 'Por Nota' tab
                                  return _buildSummaryCardByScore(
                                    totalExams: totalExams,
                                    averageScore: averageScore,
                                    lessThan8: lessThan8,
                                    between8And15: between8And15,
                                    greaterThan15: greaterThan15,
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
        user: widget.user,
      ),
    );
  }



  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFF1F2F6),
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(int aptoCount, int noAptoCount) {
    final total = aptoCount + noAptoCount;

    if (total == 0) {
      return const SizedBox.shrink();
    }

    final pieChartSections = <PieChartSectionData>[];

    if (aptoCount > 0) {
      pieChartSections.add(
        PieChartSectionData(
          color: const Color(0xFF4CAF50), // Green for apto
          value: aptoCount.toDouble(),
          title: '', // Removed title
          radius: 35,
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    if (noAptoCount > 0) {
      pieChartSections.add(
        PieChartSectionData(
          color: const Color(0xFF9E2A2B), // Red for no apto
          value: noAptoCount.toDouble(),
          title: '', // Removed title
          radius: 35,
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: PieChart(
        // Removed Stack and Center widget
        PieChartData(
          sections: pieChartSections,
          borderData: FlBorderData(show: false),
          sectionsSpace: 0,
          centerSpaceRadius: 30,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    int examCount,
    double averageScore, {
    required Color titleColor,
    required Color cardBackgroundColor,
    required Color cardBorderColor,
    int aptoCount = 0,
    int noAptoCount = 0,
    bool showPieChart = false,
    String? customMessage,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: cardBackgroundColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: cardBorderColor, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: titleColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4.0),
            if (customMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32.0),
                child: Text(
                  customMessage,
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (showPieChart)
                    Expanded(
                      child: Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          // Added SizedBox for fixed width
                          width: 100, // Example width, adjust as needed
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: _buildPieChart(aptoCount, noAptoCount),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Total: $examCount',
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        _buildFormattedLegendItem(
                          label: 'Apto',
                          count: aptoCount,
                          totalExams: examCount,
                          containerColor: const Color(0xFF4CAF50),
                          textColor: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 4.0),
                        _buildFormattedLegendItem(
                          label: 'No Apto',
                          count: noAptoCount,
                          totalExams: examCount,
                          containerColor: const Color(0xFF9E2A2B),
                          textColor: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormattedLegendItem({
    required String label,
    required int count,
    required int totalExams,
    required Color containerColor,
    required Color textColor,
  }) {
    final percentage = totalExams == 0 ? 0.0 : (count / totalExams) * 100;
    return Column(
      children: [
        Container(
          width: 80,
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          decoration: BoxDecoration(
            color: containerColor,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          '$count (${percentage.toStringAsFixed(1)}%)',
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 14,
            color: textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildPieChartByScore(
    int lessThan8,
    int between8And15,
    int greaterThan15,
  ) {
    final total = lessThan8 + between8And15 + greaterThan15;
    if (total == 0) {
      return const SizedBox.shrink();
    }

    final pieChartSections = <PieChartSectionData>[];

    if (lessThan8 > 0) {
      pieChartSections.add(
        PieChartSectionData(
          color: const Color(0xFF9E2A2B), // Red for no apto
          value: lessThan8.toDouble(),
          title: '',
          radius: 35,
        ),
      );
    }
    if (between8And15 > 0) {
      pieChartSections.add(
        PieChartSectionData(
          color: const Color(0xFF81C784), // Green for apto
          value: between8And15.toDouble(),
          title: '',
          radius: 35,
        ),
      );
    }
    if (greaterThan15 > 0) {
      pieChartSections.add(
        PieChartSectionData(
          color: const Color(0xFF4CAF50), // Green for apto
          value: greaterThan15.toDouble(),
          title: '',
          radius: 35,
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: PieChart(
        PieChartData(
          sections: pieChartSections,
          borderData: FlBorderData(show: false),
          sectionsSpace: 0,
          centerSpaceRadius: 30,
        ),
      ),
    );
  }

  Widget _buildSummaryCardByScore({
    required int totalExams,
    required double averageScore,
    required int lessThan8,
    required int between8And15,
    required int greaterThan15,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Por Nota',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4.0),
            if (totalExams == 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32.0),
                child: Text(
                  'Sin datos para este criterio',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            else
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              24.0,
                              8.0,
                              8.0,
                              8.0,
                            ),
                            child: _buildPieChartByScore(
                              lessThan8,
                              between8And15,
                              greaterThan15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 45.0),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Total: $totalExams',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          _buildFormattedLegendItem(
                            label: '< 8',
                            count: lessThan8,
                            totalExams: totalExams,
                            containerColor: const Color(0xFF9E2A2B),
                            textColor: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 4.0),
                          _buildFormattedLegendItem(
                            label: '8-15',
                            count: between8And15,
                            totalExams: totalExams,
                            containerColor: const Color(0xFF81C784),
                            textColor: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 4.0),
                          _buildFormattedLegendItem(
                            label: '> 15',
                            count: greaterThan15,
                            totalExams: totalExams,
                            containerColor: const Color(0xFF4CAF50),
                            textColor: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20.0),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Media',
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Container(
                            width: 80,
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            decoration: BoxDecoration(
                              color: averageScore >= 8
                                  ? const Color(0xFF4CAF50)
                                  : const Color(0xFF9E2A2B),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              averageScore.toStringAsFixed(2),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'Montserrat',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
    );
  }
}
