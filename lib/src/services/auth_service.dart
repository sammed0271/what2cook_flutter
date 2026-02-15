import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_models.dart';

class AuthService {
  static const String _baseUrl = 'https://what2cook-lnbl.onrender.com';
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const Duration _timeout = Duration(seconds: 30);

  // Initialize Secure Storage
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Android Options to ensure data persists correctly across app reinstalls/reboots
  AndroidOptions _getAndroidOptions() => const AndroidOptions(
        encryptedSharedPreferences: true,
      );

  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey, aOptions: _getAndroidOptions());
  }

  Future<UserResponse?> getStoredUser() async {
    final jsonStr = await _storage.read(key: _userKey, aOptions: _getAndroidOptions());
    if (jsonStr == null) return null;
    try {
      return UserResponse.fromJson(jsonDecode(jsonStr));
    } catch (e) {
      return null;
    }
  }

  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<UserResponse> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final user = UserCreate(
      username: username,
      email: email,
      password: password,
    );

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(user.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final userResponse = UserResponse.fromJson(jsonDecode(response.body));
        
        // If your backend returns a token upon registration, 
        // you would save it here like we did in the login method.
        // For now, we'll just return the user data.
        return userResponse;
        
      } else if (response.statusCode == 400) {
        final error = jsonDecode(response.body);
        throw AuthException(error['detail'] ?? 'Registration failed');
      } else {
        throw AuthException(
          'Registration failed with status ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e) {
      throw AuthException('Network error: ${e.message}');
    }
  }

  Future<TokenResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/login'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: {
              'username': username,
              'password': password,
              'grant_type': 'password',
            },
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final tokenResp = TokenResponse.fromJson(jsonDecode(response.body));

        // Save token securely
        await _storage.write(
          key: _tokenKey, 
          value: tokenResp.accessToken,
          aOptions: _getAndroidOptions(),
        );

        try {
          final userResp = await getProtected();
          await _storeUser(userResp);
        } catch (e) {
          // User fetch failed, but token is saved
        }

        return tokenResp;
      } else if (response.statusCode == 401) {
        throw AuthException('Incorrect username or password');
      } else {
        throw AuthException('Login failed with status ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw AuthException('Network error: ${e.message}');
    }
  }

  Future<UserResponse> getProtected() async {
    final token = await getToken();

    if (token == null) {
      throw AuthException('No authentication token found');
    }

    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/protected'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        // Updated: Since this returns the user, we should decode the body 
        // rather than relying solely on getStoredUser()
        final userData = UserResponse.fromJson(jsonDecode(response.body));
        await _storeUser(userData);
        return userData;
      } else if (response.statusCode == 401) {
        await logout();
        throw AuthException('Token expired. Please login again.');
      } else {
        throw AuthException('Failed to fetch user data');
      }
    } on http.ClientException catch (e) {
      throw AuthException('Network error: ${e.message}');
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey, aOptions: _getAndroidOptions());
    await _storage.delete(key: _userKey, aOptions: _getAndroidOptions());
  }

  Future<void> _storeUser(UserResponse user) async {
    await _storage.write(
      key: _userKey, 
      value: jsonEncode(user.toJson()),
      aOptions: _getAndroidOptions(),
    );
  }

  

  /// Make an authenticated HTTP POST request.
  Future<http.Response> postAuthenticated(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();
    if (token == null) {
      throw AuthException('Not authenticated');
    }

    return http.post(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    ).timeout(_timeout);
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}