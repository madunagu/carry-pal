import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class PlacePrediction {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;
  final List<String> types;

  PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
    required this.types,
  });

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    return PlacePrediction(
      placeId: json['place_id'] ?? '',
      description: json['description'] ?? '',
      mainText: json['structured_formatting']?['main_text'] ?? '',
      secondaryText: json['structured_formatting']?['secondary_text'] ?? '',
      types: List<String>.from(json['types'] ?? []),
    );
  }
}

class PlaceDetails {
  final String placeId;
  final String formattedAddress;
  final double latitude;
  final double longitude;
  final String name;

  PlaceDetails({
    required this.placeId,
    required this.formattedAddress,
    required this.latitude,
    required this.longitude,
    required this.name,
  });

  factory PlaceDetails.fromJson(Map<String, dynamic> json) {
    final location = json['geometry']?['location'];
    return PlaceDetails(
      placeId: json['place_id'] ?? '',
      formattedAddress: json['formatted_address'] ?? '',
      latitude: location?['lat']?.toDouble() ?? 0.0,
      longitude: location?['lng']?.toDouble() ?? 0.0,
      name: json['name'] ?? '',
    );
  }
}

class PlacesService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/place';

  static Future<List<PlacePrediction>> searchPlaces(String query, {String? sessionToken}) async {
    try {
      final apiKey = AppConfig.googleMapsApiKey;
      if (apiKey.isEmpty) {
        throw Exception('Google Maps API key not configured. Please check your .env file.');
      }

      if (query.trim().isEmpty) {
        return [];
      }

      final url = Uri.parse('$_baseUrl/autocomplete/json')
          .replace(queryParameters: {
            'input': query.trim(),
            'key': apiKey,
            'types': 'address',
            'components': 'country:us',
            if (sessionToken != null) 'sessiontoken': sessionToken,
          });

      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        switch (data['status']) {
          case 'OK':
            final predictions = data['predictions'] as List?;
            if (predictions != null) {
              return predictions.map((json) => PlacePrediction.fromJson(json)).toList();
            }
            return [];

          case 'ZERO_RESULTS':
            return [];

          case 'OVER_QUERY_LIMIT':
            throw Exception('API quota exceeded. Please try again later.');

          case 'REQUEST_DENIED':
            throw Exception('API request denied. Please check your API key configuration.');

          case 'INVALID_REQUEST':
            throw Exception('Invalid request. Please check your search query.');

          default:
            throw Exception('Places API error: ${data['status']} - ${data['error_message'] ?? 'Unknown error'}');
        }
      } else if (response.statusCode == 429) {
        throw Exception('Too many requests. Please wait and try again.');
      } else if (response.statusCode >= 500) {
        throw Exception('Server error. Please try again later.');
      } else {
        throw Exception('Network error: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw Exception('Request timed out. Please check your internet connection.');
      } else if (e.toString().contains('SocketException')) {
        throw Exception('No internet connection. Please check your network.');
      }
      throw Exception('Failed to search places: $e');
    }
  }

  static Future<PlaceDetails> getPlaceDetails(String placeId, {String? sessionToken}) async {
    try {
      final apiKey = AppConfig.googleMapsApiKey;
      if (apiKey.isEmpty) {
        throw Exception('Google Maps API key not configured. Please check your .env file.');
      }

      if (placeId.isEmpty) {
        throw Exception('Invalid place ID');
      }

      final url = Uri.parse('$_baseUrl/details/json')
          .replace(queryParameters: {
            'place_id': placeId,
            'key': apiKey,
            'fields': 'place_id,formatted_address,name,geometry',
            if (sessionToken != null) 'sessiontoken': sessionToken,
          });

      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        switch (data['status']) {
          case 'OK':
            final result = data['result'];
            if (result != null) {
              return PlaceDetails.fromJson(result);
            }
            throw Exception('No place details found');

          case 'NOT_FOUND':
            throw Exception('Place not found');

          case 'OVER_QUERY_LIMIT':
            throw Exception('API quota exceeded. Please try again later.');

          case 'REQUEST_DENIED':
            throw Exception('API request denied. Please check your API key configuration.');

          case 'INVALID_REQUEST':
            throw Exception('Invalid request. Please check the place ID.');

          default:
            throw Exception('Place Details API error: ${data['status']} - ${data['error_message'] ?? 'Unknown error'}');
        }
      } else if (response.statusCode == 429) {
        throw Exception('Too many requests. Please wait and try again.');
      } else if (response.statusCode >= 500) {
        throw Exception('Server error. Please try again later.');
      } else {
        throw Exception('Network error: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw Exception('Request timed out. Please check your internet connection.');
      } else if (e.toString().contains('SocketException')) {
        throw Exception('No internet connection. Please check your network.');
      }
      throw Exception('Failed to get place details: $e');
    }
  }

  static String generateSessionToken() {
    // Generate a simple session token for Places API billing optimization
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
