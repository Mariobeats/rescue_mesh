import 'package:flutter/material.dart';

class AppTheme {
  // Primary Colors
  static const Color primaryBlue = Color(0xFF1E2A78);
  static const Color secondaryBlue = Color(0xFF4A6CF7);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color emergencyRed = Color(0xFFFF5A5A);
  static const Color successGreen = Color(0xFF00C896);

  // Background Colors
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color softGrey = Color(0xFFE9EDF5);
  static const Color textDark = Color(0xFF111827);
  static const Color textGrey = Color(0xFF6B7280);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryBlue, secondaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emergencyGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFF3B3B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: backgroundLight,
    fontFamily: 'Inter',

    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBlue,
    ).copyWith(
      secondary: secondaryBlue,
      surface: cardLight,
      surfaceContainerLowest: backgroundLight,
      error: emergencyRed,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundLight,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: textDark),
    ),

    cardTheme: CardThemeData(
      color: cardLight,
      elevation: 6,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accentOrange,
        foregroundColor: Colors.white,
        elevation: 4,
        padding: const EdgeInsets.symmetric(
          horizontal: 28,
          vertical: 18,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        textStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: cardLight,
      selectedItemColor: primaryBlue,
      unselectedItemColor: textGrey,
      showUnselectedLabels: true,
      elevation: 12,
      type: BottomNavigationBarType.fixed,
    ),

    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 42,
        fontWeight: FontWeight.bold,
        color: textDark,
      ),
      headlineMedium: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textDark,
      ),
      titleLarge: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: textDark,
      ),
      bodyLarge: TextStyle(
        fontSize: 18,
        color: textGrey,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: textGrey,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: softGrey,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide.none,
      ),
      hintStyle: const TextStyle(
        color: textGrey,
        fontSize: 16,
      ),
    ),
  );

  // Custom SOS Button Style
  static BoxDecoration sosButtonDecoration = const BoxDecoration(
    gradient: emergencyGradient,
    shape: BoxShape.circle,
    boxShadow: [
      BoxShadow(
        color: Colors.redAccent,
        blurRadius: 20,
        spreadRadius: 4,
      ),
    ],
  );

  // Mesh Status Card
  static BoxDecoration meshCardDecoration = BoxDecoration(
    gradient: primaryGradient,
    borderRadius: BorderRadius.circular(28),
    boxShadow: [
      BoxShadow(
        color: primaryBlue.withAlpha(64),
        blurRadius: 15,
        offset: const Offset(0, 8),
      ),
    ],
  );

  static ThemeData? get darkTheme => null;
}
