import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'models/user.dart';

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
      // Start without login - lazy login at payment
      home: const HomeScreen(userType: UserType.customer),
    );
  }
}
