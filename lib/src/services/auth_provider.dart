import 'package:flutter/foundation.dart';
import '../models/auth_models.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthState _state = const AuthState(isAuthenticated: false, isLoading: true);

  AuthProvider(this._authService);

  AuthState get state => _state;
  bool get isAuthenticated => _state.isAuthenticated;
  UserResponse? get user => _state.user;
  String? get token => _state.token;
  String? get error => _state.error;

  Future<void> initialize() async {
    // Note: No more _authService.init() needed for Secure Storage
    final token = await _authService.getToken();
    final user = await _authService.getStoredUser();

    if (token != null && user != null) {
      _state = AuthState(
        isAuthenticated: true,
        token: token,
        user: user,
        isLoading: false,
      );
    } else {
      _state = const AuthState(isAuthenticated: false, isLoading: false);
    }
    notifyListeners();
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    _updateState(_state.copyWith(isLoading: true, error: null));

    try {
      final user = await _authService.register(
        username: username,
        email: email,
        password: password,
      );

      _updateState(
        AuthState(
          isAuthenticated: false,
          user: user,
          isLoading: false,
          error: null,
        ),
      );
      return true;
    } catch (e) {
      _updateState(_state.copyWith(isLoading: false, error: e.toString()));
      return false;
    }
  }

  /// Login with username and password.
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _updateState(_state.copyWith(isLoading: true, error: null));

    try {
      final tokenResp = await _authService.login(
        username: username,
        password: password,
      );

      // Attempt to fetch fresh user data immediately after login
      try {
        final user = await _authService.getProtected();
        _updateState(
          AuthState(
            isAuthenticated: true,
            token: tokenResp.accessToken,
            user: user,
            isLoading: false,
            error: null,
          ),
        );
      } catch (e) {
        // Fallback: If network fails but login succeeded, use stored user if available
        final storedUser = await _authService.getStoredUser();
        _updateState(
          AuthState(
            isAuthenticated: true,
            token: tokenResp.accessToken,
            user: storedUser,
            isLoading: false,
            error: null,
          ),
        );
      }
      return true;
    } catch (e) {
      _updateState(_state.copyWith(isLoading: false, error: e.toString()));
      return false;
    }
  }

  /// Refresh user information from server.
  Future<bool> refreshUser() async {
    try {
      final user = await _authService.getProtected();
      _updateState(_state.copyWith(user: user, isLoading: false, error: null));
      return true;
    } catch (e) {
      // Don't set isLoading to true here to avoid UI flickering
      _updateState(_state.copyWith(error: e.toString()));
      return false;
    }
  }

  /// Logout: Clears secure storage and resets local state
  Future<void> logout() async {
    await _authService.logout();
    _updateState(const AuthState(isAuthenticated: false, isLoading: false));
  }

  void clearError() {
    _updateState(_state.copyWith(error: null));
  }

  void _updateState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }
}
