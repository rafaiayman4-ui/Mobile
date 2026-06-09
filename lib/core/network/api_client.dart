import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';
import 'api_response.dart';

class ApiClient {
  final _storage = const FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 15);

  String _friendlyError(Object e) {
    if (e is SocketException) {
      return 'Could not reach the server. Check your connection.';
    }
    if (e is TimeoutException) {
      return 'The server is taking too long to respond.';
    }
    if (e is FormatException) {
      return 'Invalid server response.';
    }
    if (e is HandshakeException) {
      return 'Secure connection problem.';
    }
    return 'An error occurred. Please try again.';
  }

  Future<String?> _getToken() async {
    return await _storage.read(key: 'jwt');
  }

  Future<Map<String, String>> _headers(bool requireAuth) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requireAuth) {
      final token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  ApiResponse _handleResponse(http.Response res) {
    bool isSuccess = res.statusCode >= 200 && res.statusCode < 300;
    dynamic data;
    String? message;

    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded['data'];
        message = decoded['message'];
        
        // If the server wraps success flag, we can also check it
        if (decoded.containsKey('success')) {
          isSuccess = isSuccess && (decoded['success'] == true);
        }
      } else {
        data = decoded;
      }
    } catch (e) {
      // Not JSON or empty body
      data = res.body; 
    }

    if (res.statusCode == 401) {
      // In a real app, you might trigger a global force logout event here
      // e.g. EventBus or similar, but for now we just return the error.
    }

    return ApiResponse(
      success: isSuccess,
      data: data,
      message: message ?? (isSuccess ? 'Success' : 'An error occurred'),
      statusCode: res.statusCode,
    );
  }

  Future<ApiResponse> get(String endpoint, {bool auth = true}) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _headers(auth);
      final response = await http.get(url, headers: headers).timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: _friendlyError(e), statusCode: 0);
    }
  }

  Future<ApiResponse> post(String endpoint, Map<String, dynamic> body, {bool auth = true}) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _headers(auth);
      final response = await http.post(url, headers: headers, body: jsonEncode(body)).timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: _friendlyError(e), statusCode: 0);
    }
  }

  Future<ApiResponse> put(String endpoint, Map<String, dynamic> body, {bool auth = true}) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _headers(auth);
      final response = await http.put(url, headers: headers, body: jsonEncode(body)).timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: _friendlyError(e), statusCode: 0);
    }
  }

  Future<ApiResponse> delete(String endpoint, {bool auth = true}) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _headers(auth);
      final response = await http.delete(url, headers: headers).timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: _friendlyError(e), statusCode: 0);
    }
  }

  Future<ApiResponse> patch(String endpoint, Map<String, dynamic> body, {bool auth = true}) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
      final headers = await _headers(auth);
      final response = await http.patch(url, headers: headers, body: jsonEncode(body)).timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(success: false, message: _friendlyError(e), statusCode: 0);
    }
  }
}
