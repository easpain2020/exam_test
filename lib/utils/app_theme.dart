import 'package:flutter/material.dart';
import 'constants.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      visualDensity: VisualDensity.adaptivePlatformDensity,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSwatch().copyWith(
        primary: AppConstants.primaryColor,
        surface: AppConstants.backgroundColor,
      ),

      // Configuración adicional del tema
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppConstants.primaryColor, width: 2),
        ),
        // Colores de iconos dinámicos
        suffixIconColor: Colors.grey,
        prefixIconColor: Colors.grey,
        // Cuando está enfocado, usa el color primario
        focusColor: AppConstants.primaryColor,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Color(0xFFF8F9FA),
        selectedItemColor: AppConstants.primaryColor,
        unselectedItemColor: Colors.grey,
      ),
    );
  }

  // Estilos de texto
  static TextStyle get headingStyle =>
      TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white);

  static TextStyle get subHeadingStyle =>
      TextStyle(fontSize: 16, color: Colors.white70);
}
