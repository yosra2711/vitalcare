//  VitalCare — Client HTTP centralisé
//  Compatible Web + Mobile


import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {

  // URL FastAPI 
  // Flutter Web → localhost:8000
  // Android émulateur → 10.0.2.2:8000
  static const String _baseUrl = 'http://localhost:8000';

  // Clés stockage local 
  static const _keyAccessToken  = 'access_token';
  static const _keyRefreshToken = 'refresh_token';

  // Singleton 
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  
  //  Gestion des tokens (SharedPreferences — compatible web)
  

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAccessToken,  accessToken);
    await prefs.setString(_keyRefreshToken, refreshToken);
  }

  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRefreshToken);
  }

  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyRefreshToken);
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  
  //  Headers
  

  Future<Map<String, String>> _authHeaders() async {
    final token = await getAccessToken();
    return {
      'Content-Type': 'application/json',
      'Accept':       'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, String> get _basicHeaders => {
    'Content-Type': 'application/json',
    'Accept':       'application/json',
  };

  
  //  Méthodes HTTP
  

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
    bool requiresAuth = true,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint').replace(
      queryParameters: queryParams,
    );
    final headers = requiresAuth
        ? await _authHeaders()
        : _basicHeaders;

    final response = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 30));

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final headers = requiresAuth
        ? await _authHeaders()
        : _basicHeaders;

    final response = await http
        .post(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 30));

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final uri     = Uri.parse('$_baseUrl$endpoint');
    final headers = await _authHeaders();

    final response = await http
        .put(
          uri,
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 30));

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    final uri     = Uri.parse('$_baseUrl$endpoint');
    final headers = await _authHeaders();

    final response = await http
        .delete(uri, headers: headers)
        .timeout(const Duration(seconds: 30));

    return _handleResponse(response);
  }

  
  //  Gestion réponses
  

  Map<String, dynamic> _handleResponse(http.Response response) {
    final body = jsonDecode(utf8.decode(response.bodyBytes));

    switch (response.statusCode) {
      case 200:
      case 201:
        return body is Map<String, dynamic>
            ? body
            : {'data': body};

      case 401:
        throw ApiException(
          statusCode: 401,
          message:    _extractMessage(body, 'Session expirée'),
        );

      case 403:
        throw ApiException(
          statusCode: 403,
          message:    _extractMessage(body, 'Accès refusé'),
        );

      case 409:
        throw ApiException(
          statusCode: 409,
          message:    _extractMessage(body, 'Email déjà utilisé'),
        );

      case 422:
        final detail = body['detail'];
        String message = 'Données invalides';
        if (detail is List && detail.isNotEmpty) {
          message = detail.map((e) => e['msg']).join(', ');
        }
        throw ApiException(statusCode: 422, message: message);

      case 429:
        throw ApiException(
          statusCode:  429,
          message:     _extractMessage(body, 'Compte bloqué'),
          isBlocked:   true,
        );

      default:
        throw ApiException(
          statusCode: response.statusCode,
          message:    _extractMessage(body, 'Erreur inattendue'),
        );
    }
  }

  String _extractMessage(dynamic body, String fallback) {
    if (body is Map) {
      return body['detail']?.toString()
          ?? body['message']?.toString()
          ?? fallback;
    }
    return fallback;
  }

  // Refresh token 
  Future<bool> refreshAccessToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) return false;

      final response = await http.post(
        Uri.parse('$_baseUrl/api/auth/refresh'),
        headers: _basicHeaders,
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keyAccessToken, data['access_token']);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}


//  Exception personnalisée

class ApiException implements Exception {
  final int    statusCode;
  final String message;
  final bool   isBlocked;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.isBlocked = false,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}