class UserCreate {
  final String username;
  final String email;
  final String password;

  UserCreate({
    required this.username,
    required this.email,
    required this.password,
  });

  ///JSON for HTTP request body.
  Map<String, dynamic> toJson() => {
    'username': username,
    'email': email,
    'password': password,
  };
}

/// Model for JWT token response from login.
class TokenResponse {
  final String accessToken;
  final String tokenType;

  TokenResponse({required this.accessToken, this.tokenType = 'bearer'});

  /// Create instance from JSON response.
  factory TokenResponse.fromJson(Map<String, dynamic> json) => TokenResponse(
    accessToken: json['access_token'] as String,
    tokenType: json['token_type'] as String? ?? 'bearer',
  );

  /// Convert to JSON.
  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'token_type': tokenType,
  };
}

/// Model for authenticated user information.
class UserResponse {
  final int id;
  final String username;
  final String email;

  UserResponse({required this.id, required this.username, required this.email});

  /// Create instance from JSON response.
  factory UserResponse.fromJson(Map<String, dynamic> json) => UserResponse(
    id: json['id'] as int,
    username: json['username'] as String,
    email: json['email'] as String,
  );

  /// Convert to JSON.
  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'email': email,
  };
}

/// Auth state model for UI state management.
class AuthState {
  final bool isAuthenticated;
  final UserResponse? user;
  final String? token;
  final String? error;
  final bool isLoading;

  const AuthState({
    this.isAuthenticated = false,
    this.user,
    this.token,
    this.error,
    this.isLoading = false,
  });

  /// Create a copy with modified fields.
  AuthState copyWith({
    bool? isAuthenticated,
    UserResponse? user,
    String? token,
    String? error,
    bool? isLoading,
  }) => AuthState(
    isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    user: user ?? this.user,
    token: token ?? this.token,
    error: error ?? this.error,
    isLoading: isLoading ?? this.isLoading,
  );

  @override
  String toString() =>
      'AuthState(isAuthenticated: $isAuthenticated, '
      'user: $user, token: ${token != null ? '***' : 'null'}, '
      'error: $error, isLoading: $isLoading)';
}
