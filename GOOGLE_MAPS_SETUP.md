# Google Maps API Key Setup

This guide explains how to set up your Google Maps API key for the CarryPall app.

## Prerequisites

1. A Google Cloud Platform account
2. A Google Maps API key with the following APIs enabled:
   - Maps SDK for Android
   - Maps SDK for iOS (if building for iOS)
   - Geocoding API (optional, for address search)

## Setup Steps

### 1. Get Your API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the required APIs:
   - Maps SDK for Android
   - Maps SDK for iOS (if needed)
   - Geocoding API (optional)
4. Go to "Credentials" → "Create Credentials" → "API Key"
5. Copy your API key

### 2. Add API Key to .env File

1. Open the `.env` file in the root of the project
2. Add or update the `GOOGLE_MAPS_API_KEY` value:

```env
GOOGLE_MAPS_API_KEY=your_actual_api_key_here
```

### 3. Android Setup

The Android app reads the API key from the `.env` file via Flutter's `flutter_dotenv` package. However, you also need to set it in `AndroidManifest.xml`:

1. Open `android/app/src/main/AndroidManifest.xml`
2. Find the meta-data tag for Google Maps API Key
3. Replace `${GOOGLE_MAPS_API_KEY}` with your actual key, OR
4. Use a build script to inject it from the .env file

**Option A: Manual Setup (Quick)**
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ACTUAL_API_KEY_HERE"/>
```

**Option B: Automated Setup (Recommended)**
You can create a Gradle script to read from `.env` or use environment variables. For now, the Flutter side will read from `.env` and the map should work.

### 4. iOS Setup (if building for iOS)

1. Open `ios/Runner/AppDelegate.swift`
2. Add the API key in the `application(_:didFinishLaunchingWithOptions:)` method:

```swift
GMSServices.provideAPIKey("YOUR_ACTUAL_API_KEY_HERE")
```

Or use the `.env` file approach similar to Android.

### 5. Verify Setup

1. Run the app: `flutter run`
2. Navigate to a screen with a map (e.g., Location Picker, Driver Live Map)
3. The map should load without errors
4. Check the console for any API key warnings

### Troubleshooting

**Map not loading:**
- Verify the API key is correct in `.env`
- Check that the Maps SDK for Android/iOS is enabled in Google Cloud Console
- Ensure your API key has no restrictions that block your app
- Check the console logs for specific error messages

**API key not found error:**
- Ensure `.env` file exists in the project root
- Verify `GOOGLE_MAPS_API_KEY` is spelled correctly in `.env`
- Make sure `flutter_dotenv` is properly initialized in `main.dart`

**Permission errors:**
- Ensure location permissions are granted in `AndroidManifest.xml`
- Check that location services are enabled on the device

## Security Notes

- **Never commit your `.env` file** to version control
- The `.env` file is already in `.gitignore`
- For production, consider using environment variables or secure key management
- Restrict your API key in Google Cloud Console to only allow your app's package name

## Testing

To test if the API key is working:

1. The app will print a debug message on startup if the key is loaded
2. Try using the Location Picker screen
3. Check for any error messages in the console

If you see "Google Maps API Key loaded: ..." in the console, the key is being read correctly.



