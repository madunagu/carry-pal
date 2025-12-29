import 'package:flutter/foundation.dart';
import '../config/app_config.dart';

/// Service to initialize and manage Google Maps
class MapService {
  /// Initialize Google Maps with API key from environment
  static Future<void> initialize() async {
    final apiKey = AppConfig.googleMapsApiKey;
    
    if (apiKey.isEmpty || apiKey == 'YOUR_GOOGLE_MAPS_API_KEY_NOT_SET') {
      debugPrint('Warning: Google Maps API key not found. Please add GOOGLE_MAPS_API_KEY to your .env file');
      return;
    }

    // For Android, the API key is set in AndroidManifest.xml
    // For iOS, it needs to be set in AppDelegate.swift
    // This service can be used to verify the key is loaded
    debugPrint('Google Maps API Key loaded: ${apiKey.substring(0, apiKey.length > 10 ? 10 : apiKey.length)}...');
  }

  /// Get the API key (for debugging)
  static String getApiKey() {
    return AppConfig.googleMapsApiKey;
  }
}

