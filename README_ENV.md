# Environment Configuration Guide

This guide explains how to set up and use environment variables in the CarryPall app.

## Setup

1. **Copy the example file:**
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` file** with your actual API keys and configuration:
   ```env
   GOOGLE_MAPS_API_KEY=your_actual_google_maps_api_key
   API_BASE_URL=https://your-api-url.com/v1
   API_KEY=your_actual_api_key
   ```

## Required API Keys

### Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - Maps SDK for Android
   - Maps SDK for iOS
   - Geocoding API
   - Places API (optional, for address search)
4. Create credentials (API Key)
5. Restrict the API key (recommended for production)
6. Add the key to your `.env` file

### Server API Configuration

- **API_BASE_URL**: Your backend API base URL
- **API_KEY**: Your API key for authentication (if using API key auth)
- **AUTH_TOKEN**: Bearer token for authentication (if using token auth)

## Platform-Specific Setup

### Android

Add the Google Maps API key to `android/app/src/main/AndroidManifest.xml`:

```xml
<application>
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
</application>
```

**Note:** For production, you can use the environment variable:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${GOOGLE_MAPS_API_KEY}"/>
```

### iOS

Add the Google Maps API key to `ios/Runner/AppDelegate.swift`:

```swift
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

## Using AppConfig in Code

```dart
import 'package:carry_pall/config/app_config.dart';

// Get Google Maps API Key
final mapsKey = AppConfig.googleMapsApiKey;

// Get API Base URL
final apiUrl = AppConfig.apiBaseUrl;

// Get API Key
final apiKey = AppConfig.apiKey;

// Check environment
if (AppConfig.isProduction) {
  // Production-specific code
}

// Get custom environment variable
final customValue = AppConfig.getEnv('CUSTOM_KEY');
```

## Security Best Practices

1. **Never commit `.env` file** to version control
   - The `.gitignore` file already excludes `.env`
   - Always use `.env.example` as a template

2. **Use different keys for different environments**
   - Development: Use test/development keys
   - Production: Use production keys with proper restrictions

3. **Restrict API keys**
   - Google Maps: Restrict by application package name
   - Server API: Restrict by IP or domain

4. **Rotate keys regularly**
   - Update keys in production periodically
   - Revoke old keys when no longer needed

## Environment Variables Reference

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `GOOGLE_MAPS_API_KEY` | Google Maps API key | Yes | - |
| `API_BASE_URL` | Backend API base URL | No | `https://api.carrypall.com/v1` |
| `API_KEY` | API key for authentication | No | - |
| `AUTH_TOKEN` | Bearer token for authentication | No | - |
| `APP_NAME` | Application name | No | `CarryPall` |
| `APP_VERSION` | Application version | No | `1.0.0` |
| `ENVIRONMENT` | Environment (development/production) | No | `development` |
| `STRIPE_PUBLIC_KEY` | Stripe public key | No | - |
| `PAYPAL_CLIENT_ID` | PayPal client ID | No | - |
| `FCM_SERVER_KEY` | Firebase Cloud Messaging key | No | - |
| `ANALYTICS_KEY` | Analytics service key | No | - |

## Troubleshooting

### Error: "Error loading .env file"
- Make sure `.env` file exists in the project root
- Check that the file is not empty
- Verify file format (no spaces around `=`)

### Google Maps not loading
- Verify API key is correct
- Check that required APIs are enabled in Google Cloud Console
- Ensure API key restrictions allow your app
- For Android: Check `AndroidManifest.xml` configuration
- For iOS: Check `AppDelegate.swift` configuration

### API calls failing
- Verify `API_BASE_URL` is correct
- Check `API_KEY` or `AUTH_TOKEN` if using authentication
- Ensure backend server is accessible
- Check network connectivity



