import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';

/// Lightweight HTTP client for communicating with the FastAPI backend.
class ApiService {
  final http.Client _client;
  final String baseUrl;

  ApiService({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? AppConstants.apiBaseUrl;

  /// Sends a GET request to [endpoint].
  /// Returns decoded JSON body on success.
  /// Throws [ApiException] on non-200 responses.
  Future<dynamic> get(String endpoint) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final response = await _client.get(
      uri,
      headers: _headers(),
    );
    return _handleResponse(response);
  }

  /// Sends a POST request to [endpoint] with [body] as JSON.
  /// Returns decoded JSON body on success.
  /// Throws [ApiException] on non-200 responses.
  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final response = await _client.post(
      uri,
      headers: _headers(),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body);
    }
    final message = _extractErrorMessage(response);
    throw ApiException(
      statusCode: response.statusCode,
      message: message,
    );
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        return body['detail']?.toString() ??
            body['message']?.toString() ??
            'Unknown error';
      }
    } catch (_) {}
    return 'Request failed with status ${response.statusCode}';
  }

  void dispose() {
    _client.close();
  }
}

/// Exception thrown when the API returns a non-2xx status code.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}
