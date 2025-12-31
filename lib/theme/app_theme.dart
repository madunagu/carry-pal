import 'package:flutter/material.dart';

class AppTheme {
  // Color Palette
  static const Color primaryOrange = Color(0xFFFF6B35); // Complementary orange
  static const Color primaryBlue = Color(0xFFB5A8FC); // Blue #B5A8FC
  static const Color darkBlue = Color(0xFF4A5D7A); // Slightly darker blue for alternating
  static const Color lightBlue = Color(0xFFDBEAFE);
  static const Color lightGray = Color(0xFFf2f3f7);//#f2f3f7
  static const Color lightOrange = Color(0xFFFFE5D9);
  static const Color background = Color(0xFFFFFFFF); // White background
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF10110e);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFFFF6B35);

  // Gradient Colors for B5A8FC
  static const Color secondaryLight = Color(0xFFD4D0FF); // Lighter version
  static const Color secondaryDark = Color(0xFF9B8AF0);  // Darker version
  
  // Status Colors
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusBatched = Color(0xFF3B82F6);
  static const Color statusInTransit = Color(0xFF8B5CF6);
  static const Color statusDelivered = Color(0xFF10B981);
  static const Color statusDelayed = Color(0xFFEF4444);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.light(
        primary: primaryOrange,
        secondary: primaryBlue,
        surface: surface,
        background: background,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
        onBackground: textPrimary,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22, // Increased font size
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardTheme(
        color: primaryBlue.withOpacity(0.08), // Light blue background for cards
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // More rounded
          side: BorderSide(color: primaryBlue.withOpacity(0.2), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20), // More rounded
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: primaryOrange, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18), // Increased padding
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryOrange,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18), // Increased padding
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50), // Fully rounded
          ),
          elevation: 0,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primaryOrange,
        unselectedItemColor: textSecondary,
        selectedLabelStyle: const TextStyle(
          fontSize: 14, // Increased font size
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        // Add rounded corners to bottom navigation bar
        landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 36, // Increased
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          fontSize: 32, // Increased
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        displaySmall: TextStyle(
          fontSize: 28, // Increased
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.3,
        ),
        headlineMedium: TextStyle(
          fontSize: 24, // Increased
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: -0.2,
        ),
        titleLarge: TextStyle(
          fontSize: 22, // Increased
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 18, // Increased
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 18, // Increased
          fontWeight: FontWeight.normal,
          color: textPrimary,
          height: 1.6, // Increased line height
        ),
        bodyMedium: TextStyle(
          fontSize: 16, // Increased
          fontWeight: FontWeight.normal,
          color: textPrimary,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontSize: 14, // Increased
          fontWeight: FontWeight.normal,
          color: textSecondary,
          height: 1.4,
        ),
      ),
    );
  }
}
