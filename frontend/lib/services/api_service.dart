import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

/// An error returned by (or while talking to) the backend.
/// [statusCode] is the HTTP status when the server answered, null otherwise.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// The request never reached the server (offline, wrong address, server stopped).
class ApiConnectionException extends ApiException {
  const ApiConnectionException() : super("Can't reach the server.");
}

/// The server did not answer in time.
class ApiTimeoutException extends ApiException {
  const ApiTimeoutException() : super('The server took too long to respond.');
}

class ApiService {
  // Optional override, e.g.:
  //   flutter run --dart-define=API_BASE_URL=http://192.168.1.5:8000
  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Backend address.
  /// - If API_BASE_URL was passed, that is used.
  /// - On web, it uses the same host the page was loaded from (so it works on
  ///   the laptop via localhost/herbavision.com and on a phone via the
  ///   laptop's IP address), with the backend port 8000.
  /// - On Android/iOS apps, it falls back to the fixed LAN address below.
  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) return 'http://${Uri.base.host}:8000';
    return 'http://192.168.1.18:8000';
  }

  /// How long login/register wait before giving up, so a stuck server never
  /// leaves a spinner running forever.
  static const Duration _authTimeout = Duration(seconds: 15);

  /// DEMO ONLY: slows login/register so the Loading state stays on screen
  /// long enough to see and screenshot. Set to Duration.zero to turn it off.
  static const Duration _demoDelay = Duration.zero;

  /// DEMO ONLY: true makes every login/register fail with "Can't reach the
  /// server" after the delay, so you can screenshot the Error state and press
  /// Retry without stopping the backend. Set back to false for Success.
  static const bool _demoFail = false;

  static Future<http.Response> _send(Future<http.Response> request) async {
    try {
      return await request.timeout(_authTimeout);
    } on TimeoutException {
      throw const ApiTimeoutException();
    } catch (_) {
      throw const ApiConnectionException();
    }
  }

  static String _detail(http.Response response, String fallback) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['detail'] is String) {
        return data['detail'] as String;
      }
    } catch (_) {}
    return fallback;
  }

  static Future<Map<String, dynamic>> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    await Future.delayed(_demoDelay);
    if (_demoFail) throw const ApiConnectionException();
    final response = await _send(http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'display_name': displayName,
        'email': email,
        'password': password,
      }),
    ));

    if (response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(
      _detail(response, 'Registration failed'),
      statusCode: response.statusCode,
    );
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(_demoDelay);
    if (_demoFail) throw const ApiConnectionException();
    final response = await _send(http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    ));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(
      _detail(response, 'Login failed'),
      statusCode: response.statusCode,
    );
  }

  /// Changes the signed-in user's password.
  /// Throws an [ApiException] (with the HTTP status) if the server refuses,
  /// for example 400 when the current password is wrong.
  static Future<void> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _send(http.post(
      Uri.parse('$baseUrl/auth/change-password'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'current_password': currentPassword,
        'new_password': newPassword,
      }),
    ));

    if (response.statusCode == 200) return;
    throw ApiException(
      _detail(response, 'Could not change password'),
      statusCode: response.statusCode,
    );
  }

  // ---- Reports ----

  /// Sends a new issue report for the signed-in user.
  static Future<Map<String, dynamic>> submitReport({
    required String token,
    required String type,
    required String title,
    required String description,
  }) async {
    final response = await _send(http.post(
      Uri.parse('$baseUrl/reports'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'type': type,
        'title': title,
        'description': description,
      }),
    ));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(
      _detail(response, 'Could not submit report'),
      statusCode: response.statusCode,
    );
  }

  /// The signed-in user's reports, newest first.
  static Future<List<Map<String, dynamic>>> fetchMyReports(
      String token) async {
    final response = await _send(http.get(
      Uri.parse('$baseUrl/reports/me'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    ));

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(
          jsonDecode(response.body) as List);
    }
    throw ApiException(
      _detail(response, 'Could not load reports'),
      statusCode: response.statusCode,
    );
  }

  // ---- Scans ----

  static Future<Map<String, dynamic>> getStats(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/scans/stats'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load stats');
    }
  }

  static Future<List<dynamic>> getScans(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/scans/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load scans');
    }
  }

  static Future<Map<String, dynamic>> createScan({
    required String token,
    required String plantName,
    String? latinName,
    required double confidence,
    bool savedToLibrary = false,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/scans/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'plant_name': plantName,
        'latin_name': latinName,
        'confidence': confidence,
        'saved_to_library': savedToLibrary,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to save scan');
    }
  }

  /// Full URL for a stored scan image, or null if the scan has none.
  static String? scanImageUrl(String? path) =>
      (path == null || path.isEmpty) ? null : '$baseUrl/uploads/$path';

  /// Attaches the leaf photo to a scan that was already saved.
  static Future<void> uploadScanImage({
    required String token,
    required int scanId,
    required Uint8List bytes,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/scans/$scanId/image'),
    )
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(http.MultipartFile.fromBytes('image', bytes,
          filename: 'scan.jpg'));

    final streamed = await request.send();
    if (streamed.statusCode != 200) {
      throw Exception('Failed to upload scan image');
    }
  }

  // ---- Herb information (from the leaf_items table) ----

  /// Stored info for one herb (description, benefits, traditional uses,
  /// risks, precautions), or null if it can't be loaded.
  static Future<Map<String, dynamic>?> getHerbInfo(String latinName) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/herbs/lookup')
            .replace(queryParameters: {'name': latinName}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  /// Every herb in the database, for the Herb library.
  static Future<List<dynamic>> getHerbs() async {
    final response = await http.get(Uri.parse('$baseUrl/herbs/'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to load herbs');
  }

  // ---- Saved herbs (per signed-in user) ----

  /// The signed-in user's saved herbs. Each item contains 'latin_name'.
  static Future<List<dynamic>> getSavedHerbs(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/herbs/saved'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to load saved herbs');
  }

  /// Saves or un-saves a herb for the signed-in user.
  static Future<void> setHerbSaved({
    required String token,
    required String latinName,
    required bool saved,
  }) async {
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    final response = saved
        ? await http.post(
            Uri.parse('$baseUrl/herbs/saved'),
            headers: headers,
            body: jsonEncode({'latin_name': latinName}),
          )
        : await http.delete(
            Uri.parse('$baseUrl/herbs/saved')
                .replace(queryParameters: {'latin_name': latinName}),
            headers: headers,
          );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to update saved herb');
    }
  }
}