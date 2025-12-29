import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding_screen.dart';

void main() {
  runApp(const CarryPallApp());
}

class CarryPallApp extends StatelessWidget {
  const CarryPallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CarryPall',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const OnboardingScreen(),
    );
  }
}
