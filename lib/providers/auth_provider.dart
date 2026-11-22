import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider((ref) => AuthService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? error;

  AuthState({
    this.isLoading = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    UserModel? user,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(AuthState(isLoading: true)) {
    ApiService.onUnauthorized = handleSessionExpired;
    checkAuth();
  }

  void handleSessionExpired() {
    if (state.user != null) {
      state = AuthState(
        isLoading: false,
        user: null,
        error: 'Sesi berakhir atau akun dinonaktifkan. Silakan masuk kembali.',
      );
    }
  }

  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);
    final user = await _authService.getMe();
    state = state.copyWith(isLoading: false, user: user);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authService.login(email, password);
    
    if (result['success'] == true) {
      state = state.copyWith(isLoading: false, user: result['user']);
      return true;
    } else {
      state = state.copyWith(isLoading: false, error: result['message']);
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _authService.logout();
    state = AuthState(isLoading: false, user: null);
  }
}
