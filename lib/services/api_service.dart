import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/parcel.dart';
import '../models/route.dart';
import '../models/batch.dart';
import '../models/user.dart';
import '../config/app_config.dart';

/// Highly configurable network service for API integration
/// Supports multiple authentication methods and customizable endpoints
class ApiService {
  // Configuration - easily swap endpoints and auth methods
  static String get baseUrl => AppConfig.apiBaseUrl;
  static String? get apiKey => AppConfig.apiKey.isEmpty ? null : AppConfig.apiKey;
  static String? get authToken => AppConfig.authToken;
  static Map<String, String>? customHeaders; // Custom headers

  /// Get default headers with optional authentication
  static Map<String, String> _getHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Add API key if provided
    if (apiKey != null) {
      headers['X-API-Key'] = apiKey!;
    }

    // Add Bearer token if provided
    if (authToken != null) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    // Add custom headers if provided
    if (customHeaders != null) {
      headers.addAll(customHeaders!);
    }

    return headers;
  }

  /// Generic GET request
  static Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl$endpoint');
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final response = await http.get(uri, headers: _getHeaders());

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw ApiException(
          'GET request failed: ${response.statusCode}',
          response.statusCode,
        );
      }
    } catch (e) {
      throw ApiException('Network error: $e', 0);
    }
  }

  /// Generic POST request
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http.post(
        uri,
        headers: _getHeaders(),
        body: json.encode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw ApiException(
          'POST request failed: ${response.statusCode}',
          response.statusCode,
        );
      }
    } catch (e) {
      throw ApiException('Network error: $e', 0);
    }
  }

  /// Generic PUT request
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http.put(
        uri,
        headers: _getHeaders(),
        body: json.encode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw ApiException(
          'PUT request failed: ${response.statusCode}',
          response.statusCode,
        );
      }
    } catch (e) {
      throw ApiException('Network error: $e', 0);
    }
  }

  /// Generic DELETE request
  static Future<void> delete(String endpoint) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final response = await http.delete(uri, headers: _getHeaders());

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          'DELETE request failed: ${response.statusCode}',
          response.statusCode,
        );
      }
    } catch (e) {
      throw ApiException('Network error: $e', 0);
    }
  }

  // ========== Parcel API Methods ==========

  /// Fetch all parcels for the current user
  static Future<List<Parcel>> fetchParcels({UserType? userType}) async {
    // Placeholder - replace with actual API call
    // final response = await get('/parcels', queryParams: {'type': userType?.name});
    // return (response['data'] as List).map((p) => Parcel.fromJson(p)).toList();
    throw UnimplementedError('Implement fetchParcels with your API');
  }

  /// Create a new parcel
  static Future<Parcel> createParcel(Map<String, dynamic> parcelData) async {
    // Placeholder - replace with actual API call
    // final response = await post('/parcels', parcelData);
    // return Parcel.fromJson(response['data']);
    throw UnimplementedError('Implement createParcel with your API');
  }

  /// Update parcel status
  static Future<Parcel> updateDelivery(
    String parcelId,
    ParcelStatus status,
  ) async {
    // Placeholder - replace with actual API call
    // final response = await put('/parcels/$parcelId', {'status': status.name});
    // return Parcel.fromJson(response['data']);
    throw UnimplementedError('Implement updateDelivery with your API');
  }

  /// Get parcel details
  static Future<Parcel> getParcel(String parcelId) async {
    // Placeholder - replace with actual API call
    // final response = await get('/parcels/$parcelId');
    // return Parcel.fromJson(response['data']);
    throw UnimplementedError('Implement getParcel with your API');
  }

  // ========== Route API Methods ==========

  /// Fetch routes for driver
  static Future<List<Route>> fetchRoutes({String? driverId}) async {
    // Placeholder - replace with actual API call
    // final response = await get('/routes', queryParams: {'driverId': driverId});
    // return (response['data'] as List).map((r) => Route.fromJson(r)).toList();
    throw UnimplementedError('Implement fetchRoutes with your API');
  }

  /// Get route details
  static Future<Route> getRoute(String routeId) async {
    // Placeholder - replace with actual API call
    // final response = await get('/routes/$routeId');
    // return Route.fromJson(response['data']);
    throw UnimplementedError('Implement getRoute with your API');
  }

  // ========== Batch API Methods ==========

  /// Get batch suggestions for parcels
  static Future<List<Batch>> getBatchSuggestions(List<String> parcelIds) async {
    // Placeholder - replace with actual API call
    // final response = await post('/batches/suggestions', {'parcelIds': parcelIds});
    // return (response['data'] as List).map((b) => Batch.fromJson(b)).toList();
    throw UnimplementedError('Implement getBatchSuggestions with your API');
  }

  /// Confirm batch
  static Future<Batch> confirmBatch(String batchId) async {
    // Placeholder - replace with actual API call
    // final response = await post('/batches/$batchId/confirm', {});
    // return Batch.fromJson(response['data']);
    throw UnimplementedError('Implement confirmBatch with your API');
  }

  // ========== Payment API Methods ==========

  /// Process payment
  static Future<Map<String, dynamic>> processPayment(
    Map<String, dynamic> paymentData,
  ) async {
    // Placeholder - replace with actual API call
    // final response = await post('/payments', paymentData);
    // return response['data'];
    throw UnimplementedError('Implement processPayment with your API');
  }

  /// Get payment status
  static Future<Map<String, dynamic>> getPaymentStatus(String paymentId) async {
    // Placeholder - replace with actual API call
    // final response = await get('/payments/$paymentId');
    // return response['data'];
    throw UnimplementedError('Implement getPaymentStatus with your API');
  }

  // ========== Review API Methods ==========

  /// Submit delivery review
  static Future<void> submitReview(Map<String, dynamic> reviewData) async {
    // Placeholder - replace with actual API call
    // await post('/reviews', reviewData);
    throw UnimplementedError('Implement submitReview with your API');
  }

  // ========== Authentication Methods ==========

  /// Login with email/password
  static Future<User> login(String email, String password) async {
    // Placeholder - replace with actual API call
    // final response = await post('/auth/login', {'email': email, 'password': password});
    // authToken = response['token'];
    // return User.fromJson(response['user']);
    throw UnimplementedError('Implement login with your API');
  }

  /// Login with phone
  static Future<User> loginWithPhone(String phone, String otp) async {
    // Placeholder - replace with actual API call
    // final response = await post('/auth/login/phone', {'phone': phone, 'otp': otp});
    // authToken = response['token'];
    // return User.fromJson(response['user']);
    throw UnimplementedError('Implement loginWithPhone with your API');
  }

  /// Register new user
  static Future<User> register(Map<String, dynamic> userData) async {
    // Placeholder - replace with actual API call
    // final response = await post('/auth/register', userData);
    // authToken = response['token'];
    // return User.fromJson(response['user']);
    throw UnimplementedError('Implement register with your API');
  }
}

/// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

