import 'package:flutter/material.dart';

class AppTheme {
  // Modern Flat Color Palette
  static const Color primary = Color(0xFF6366F1); // Modern indigo
  static const Color primaryLight = Color(0xFFA5B4FC); // Light indigo
  static const Color primaryDark = Color(0xFF4338CA); // Dark indigo

  static const Color secondary = Color(0xFFF59E0B); // Warm amber
  static const Color secondaryLight = Color(0xFFFCD34D); // Light amber
  static const Color secondaryDark = Color(0xFFD97706); // Dark amber

  static const Color accent = Color(0xFFEC4899); // Pink accent
  static const Color accentLight = Color(0xFFF9A8D4); // Light pink
  static const Color accentDark = Color(0xFFBE185D); // Dark pink

  // Neutral Colors
  static const Color background = Color(0xFFFAFAFA); // Off-white background
  static const Color surface = Color(0xFFFFFFFF); // Pure white surface
  static const Color surfaceVariant = Color(0xFFF8FAFC); // Light gray surface

  static const Color textPrimary = Color(0xFF1E293B); // Dark slate
  static const Color textSecondary = Color(0xFF64748B); // Medium slate
  static const Color textMuted = Color(0xFF94A3B8); // Light slate

  static const Color border = Color(0xFFE2E8F0); // Light border
  static const Color borderDark = Color(0xFFCBD5E1); // Darker border

  // Status Colors
  static const Color success = Color(0xFF10B981); // Emerald
  static const Color successLight = Color(0xFFD1FAE5); // Light emerald
  static const Color successDark = Color(0xFF047857); // Dark emerald

  static const Color error = Color(0xFFEF4444); // Red
  static const Color errorLight = Color(0xFFFEE2E2); // Light red
  static const Color errorDark = Color(0xFFDC2626); // Dark red

  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color warningLight = Color(0xFFFEF3C7); // Light amber
  static const Color warningDark = Color(0xFFD97706); // Dark amber

  static const Color info = Color(0xFF3B82F6); // Blue
  static const Color infoLight = Color(0xFFDBEAFE); // Light blue
  static const Color infoDark = Color(0xFF1D4ED8); // Dark blue

  // Status Colors (mapped to semantic colors for backward compatibility)
  static Color get statusPending => warning;
  static Color get statusBatched => info;
  static Color get statusInTransit => primary;
  static Color get statusDelivered => success;
  static Color get statusDelayed => error;

  // Legacy colors for backward compatibility (will be gradually replaced)
  static const Color primaryOrange = Color(0xFFFF6B35);
  static const Color primaryBlue = Color(0xFFB5A8FC);
  static const Color darkBlue = Color(0xFF4A5D7A);
  static const Color lightBlue = Color(0xFFDBEAFE);
  static const Color lightGray = Color(0xFFf2f3f7);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: secondary,
        tertiary: accent,
        surface: surface,
        background: background,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
        onBackground: textPrimary,
        onError: Colors.white,
        surfaceTint: Colors.transparent,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
      ),
      cardTheme: CardTheme(
        color: surface,
        elevation: 2,
        shadowColor: textPrimary.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        elevation: 4,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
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

  // Gradient Utilities
  static LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static LinearGradient surfaceGradient = LinearGradient(
    colors: [surface, surfaceVariant],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static LinearGradient cardGradient = LinearGradient(
    colors: [surface, Color(0xFFF1F5F9)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
