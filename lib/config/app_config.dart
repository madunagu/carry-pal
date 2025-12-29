import 'package:flutter_dotenv/flutter_dotenv.dart';

/// App configuration service for managing environment variables
/// Load environment variables from .env file
class AppConfig {
  // Private constructor
  AppConfig._();

  // Initialize the configuration
  static Future<void> initialize() async {
    await dotenv.load(fileName: ".env");
  }

  // Google Maps Configuration
  static String get googleMapsApiKey {
    return dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
  }

  // Server API Configuration
  static String get apiBaseUrl {
    return dotenv.env['API_BASE_URL'] ?? 'https://api.carrypall.com/v1';
  }

  static String get apiKey {
    return dotenv.env['API_KEY'] ?? '';
  }

  static String? get authToken {
    final token = dotenv.env['AUTH_TOKEN'];
    return token?.isEmpty ?? true ? null : token;
  }

  // App Configuration
  static String get appName {
    return dotenv.env['APP_NAME'] ?? 'CarryPall';
  }

  static String get appVersion {
    return dotenv.env['APP_VERSION'] ?? '1.0.0';
  }

  static String get environment {
    return dotenv.env['ENVIRONMENT'] ?? 'development';
  }

  static bool get isProduction {
    return environment.toLowerCase() == 'production';
  }

  static bool get isDevelopment {
    return environment.toLowerCase() == 'development';
  }

  // Payment Configuration
  static String? get stripePublicKey {
    final key = dotenv.env['STRIPE_PUBLIC_KEY'];
    return key?.isEmpty ?? true ? null : key;
  }

  static String? get paypalClientId {
    final id = dotenv.env['PAYPAL_CLIENT_ID'];
    return id?.isEmpty ?? true ? null : id;
  }

  // Push Notifications
  static String? get fcmServerKey {
    final key = dotenv.env['FCM_SERVER_KEY'];
    return key?.isEmpty ?? true ? null : key;
  }

  // Analytics
  static String? get analyticsKey {
    final key = dotenv.env['ANALYTICS_KEY'];
    return key?.isEmpty ?? true ? null : key;
  }

  // Google Sign In
  static String? get googleClientId {
    final id = dotenv.env['GOOGLE_CLIENT_ID'];
    return id?.isEmpty ?? true ? null : id;
  }

  // Helper method to get any environment variable
  static String? getEnv(String key) {
    return dotenv.env[key];
  }

  // Helper method to check if environment variable exists
  static bool hasEnv(String key) {
    return dotenv.env.containsKey(key) && dotenv.env[key]!.isNotEmpty;
  }
}

