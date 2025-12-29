import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'models/user.dart';
import 'config/app_config.dart';
import 'services/map_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  try {
    await AppConfig.initialize();
    
    // Initialize Google Maps with API key
    try {
      await MapService.initialize();
    } catch (e) {
      debugPrint('Warning: Google Maps initialization: $e');
      // Continue without maps for development
    }
  } catch (e) {
    debugPrint('Error loading .env file: $e');
    // Continue without .env file for development
  }
  
  runApp(const CarryPallApp());
}

class CarryPallApp extends StatefulWidget {
  const CarryPallApp({super.key});

  @override
  State<CarryPallApp> createState() => _CarryPallAppState();
}

class _CarryPallAppState extends State<CarryPallApp> {
  bool _isOnboardingCompleted = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isOnboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'CarryPall',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: _isOnboardingCompleted
          ? const HomeScreen(userType: UserType.customer)
          : const OnboardingScreen(),
    );
  }
}
