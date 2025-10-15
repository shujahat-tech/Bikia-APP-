import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/fingerprint.dart';
import '../models/api_models.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.4.1'; // ESP32 hotspot default IP
  static const Duration timeout = Duration(seconds: 30);
  static const Duration _retryInitialDelay = Duration(milliseconds: 400);
  static const int _retryMaxAttempts = 3;

  static Future<http.Response> _retryRequest(Future<http.Response> Function() request) async {
    int attempt = 0;
    Duration delay = _retryInitialDelay;
    while (true) {
      attempt++;
      try {
        final res = await request();
        if (res.statusCode >= 500 && attempt < _retryMaxAttempts) {
          await Future.delayed(delay);
          delay *= 2;
          continue;
        }
        return res;
      } on TimeoutException {
        if (attempt < _retryMaxAttempts) {
          await Future.delayed(delay);
          delay *= 2;
          continue;
        }
        rethrow;
      } catch (_) {
        if (attempt < _retryMaxAttempts) {
          await Future.delayed(delay);
          delay *= 2;
          continue;
        }
        rethrow;
      }
    }
  }

  // Get stored token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Store token
  static Future<void> storeToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Clear token
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Login user - ESP32 endpoint
  static Future<ApiResponse<User>> login(LoginRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      ).timeout(timeout);

      final responseData = jsonDecode(response.body);
      
      if (response.statusCode == 200 && responseData['token'] != null) {
        final user = User(
          username: request.username,
          token: responseData['token'],
          lastLogin: DateTime.now(),
        );
        await storeToken(user.token);
        return ApiResponse<User>(
          success: true,
          message: 'Login successful',
          data: user,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse<User>(
          success: false,
          message: responseData['error'] ?? 'Login failed',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<User>(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Change password - ESP32 endpoint
  static Future<ApiResponse<void>> changePassword(ChangePasswordRequest request) async {
    try {
      final token = await getToken();
      if (token == null) {
        return ApiResponse<void>(
          success: false,
          message: 'No authentication token found',
        );
      }

      final response = await http.post(
        Uri.parse('$baseUrl/changepassword'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'oldpassword': request.oldPassword,
          'newpassword': request.newPassword,
        }),
      ).timeout(timeout);

      final responseData = jsonDecode(response.body);
      
      return ApiResponse<void>(
        success: response.statusCode == 200 && responseData['status'] == 'Password changed',
        message: responseData['status'] ?? 'Password change failed',
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get all fingerprints - ESP32 endpoint
  static Future<ApiResponse<List<Fingerprint>>> getFingerprints() async {
    try {
      final token = await getToken();
      if (token == null) {
        return ApiResponse<List<Fingerprint>>(
          success: false,
          message: 'No authentication token found',
        );
      }

      final response = await _retryRequest(() => http
          .get(
            Uri.parse('$baseUrl/list'),
            headers: {
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(timeout));

      final dynamic responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        List<dynamic> listJson = const [];

        if (responseData is List) {
          listJson = responseData;
        } else if (responseData is Map<String, dynamic>) {
          // Common keys ESP32 sketches may use
          final dynamic maybeList = responseData['data'] ??
              responseData['fingerprints'] ??
              responseData['list'] ??
              responseData['users'] ??
              responseData['items'];
          if (maybeList is List) {
            listJson = maybeList;
          }
        }

        final fingerprints = listJson
            .whereType<dynamic>()
            .map((json) => json is Map<String, dynamic>
                ? Fingerprint.fromJson(json)
                : Fingerprint.fromJson({'name': json.toString()}))
            .toList();

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fingerprints_cache', jsonEncode(listJson));

        return ApiResponse<List<Fingerprint>>(
          success: true,
          message: 'Fingerprints retrieved successfully',
          data: fingerprints,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse<List<Fingerprint>>(
          success: false,
          message: (responseData is Map && responseData['message'] is String)
              ? responseData['message']
              : 'Failed to retrieve fingerprints',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final cached = prefs.getString('fingerprints_cache');
        if (cached != null) {
          final List<dynamic> listJson = jsonDecode(cached) as List<dynamic>;
          final fingerprints = listJson
              .whereType<dynamic>()
              .map((json) => json is Map<String, dynamic>
                  ? Fingerprint.fromJson(json)
                  : Fingerprint.fromJson({'name': json.toString()}))
              .toList();
          return ApiResponse<List<Fingerprint>>(
            success: true,
            message: 'Showing cached fingerprints (offline)',
            data: fingerprints,
          );
        }
      } catch (_) {}
      return ApiResponse<List<Fingerprint>>(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Add fingerprint - ESP32 endpoint
  static Future<ApiResponse<Fingerprint>> addFingerprint(String name) async {
    try {
      final token = await getToken();
      if (token == null) {
        return ApiResponse<Fingerprint>(
          success: false,
          message: 'No authentication token found',
        );
      }

      final response = await _retryRequest(() => http
          .post(
            Uri.parse('$baseUrl/add'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'name': name}),
          )
          .timeout(timeout));

      final dynamic responseData = jsonDecode(response.body);

      final String statusValue = (responseData is Map && responseData['status'] != null)
          ? responseData['status'].toString().toLowerCase()
          : '';

      if (response.statusCode == 200 &&
          (statusValue == 'success' || statusValue == 'ok' || statusValue == 'added')) {
        final dynamic rawId = (responseData is Map)
            ? (responseData['id'] ?? responseData['fingerId'] ?? responseData['finger_id'] ?? responseData['index'])
            : null;
        final fingerprint = Fingerprint(
          id: rawId != null ? rawId.toString() : '',
          name: name,
          createdAt: DateTime.now(),
        );
        return ApiResponse<Fingerprint>(
          success: true,
          message: (responseData is Map && responseData['message'] is String)
              ? responseData['message']
              : 'Fingerprint added successfully',
          data: fingerprint,
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse<Fingerprint>(
          success: false,
          message: (responseData is Map && responseData['message'] is String)
              ? responseData['message']
              : 'Failed to add fingerprint',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Fingerprint>(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Delete fingerprint - ESP32 endpoint
  static Future<ApiResponse<void>> deleteFingerprint(String id) async {
    try {
      final token = await getToken();
      if (token == null) {
        return ApiResponse<void>(
          success: false,
          message: 'No authentication token found',
        );
      }

      final response = await _retryRequest(() => http
          .post(
            Uri.parse('$baseUrl/delete'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'id': int.tryParse(id) ?? id,
            }),
          )
          .timeout(timeout));

      final dynamic responseData = jsonDecode(response.body);

      final String statusValue = (responseData is Map && responseData['status'] != null)
          ? responseData['status'].toString().toLowerCase()
          : '';

      return ApiResponse<void>(
        success: response.statusCode == 200 &&
            (statusValue == 'success' || statusValue == 'ok' || statusValue == 'deleted'),
        message: (responseData is Map && responseData['message'] is String)
            ? responseData['message']
            : (statusValue.isNotEmpty ? 'Delete $statusValue' : 'Failed to delete fingerprint'),
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Factory Reset - ESP32 endpoint
  static Future<ApiResponse<void>> factoryReset() async {
    try {
      final token = await getToken();
      if (token == null) {
        return ApiResponse<void>(
          success: false,
          message: 'No authentication token found',
        );
      }

      final response = await http.post(
        Uri.parse('$baseUrl/reset'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(timeout);

      final responseData = jsonDecode(response.body);
      
      return ApiResponse<void>(
        success: response.statusCode == 200 && responseData['status'] == 'Factory Reset Done',
        message: responseData['status'] ?? 'Factory reset failed',
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Logout
  static Future<void> logout() async {
    await clearToken();
  }
}
