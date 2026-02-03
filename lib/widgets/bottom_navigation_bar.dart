import 'package:examen_test/screens/home_screen.dart';
import 'package:examen_test/screens/category_screen.dart';
import 'package:examen_test/screens/profile_screen.dart';
import 'package:examen_test/screens/statistics_screen.dart';
import 'package:examen_test/utils/no_animation_page_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final User user;

  const CustomBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment),
          label: 'Examenes',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: 'Estadistica',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
      ],
      currentIndex: selectedIndex,
      onTap: (index) {
        if (index == selectedIndex) return;

        onItemTapped(index);

        switch (index) {
          case 0:
            Navigator.pushReplacement(
              context,
              NoAnimationPageRoute(
                builder: (context) => HomeScreen(user: user),
              ),
            );
            break;
          case 1:
            Navigator.pushReplacement(
              context,
              NoAnimationPageRoute(
                builder: (context) => CategoryScreen(user: user),
              ),
            );
            break;
          case 2:
            Navigator.pushReplacement(
              context,
              NoAnimationPageRoute(
                builder: (context) => StatisticsScreen(user: user),
              ),
            );
            break;
          case 3:
            Navigator.pushReplacement(
              context,
              NoAnimationPageRoute(
                builder: (context) => ProfileScreen(user: user),
              ),
            );
            break;
        }
      },
      type: BottomNavigationBarType.fixed,
    );
  }
}
