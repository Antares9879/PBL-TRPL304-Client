import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/offline_sync_service.dart';

final authServiceProvider = Provider((ref) => AuthService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

class AuthState {
  final bool isLoading;
  final UserModel? user;
  final DateTime? expiresAt;
  final String? error;

  AuthState({
    this.isLoading = false,
    this.user,
    this.expiresAt,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    UserModel? user,
    DateTime? expiresAt,
    String? error,
    bool clearError = false,
    bool clearExpiresAt = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      expiresAt: clearExpiresAt ? null : (expiresAt ?? this.expiresAt),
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

  void handleSessionExpired([String? serverMessage]) {
    final normalized = serverMessage?.trim() ?? '';
    final message = normalized.isNotEmpty
        ? (normalized.toLowerCase().contains('nonaktif')
            ? 'Akun dinonaktifkan. Hubungi Admin jika ini keliru.'
            : 'Sesi telah berakhir ($normalized). Silakan masuk kembali.')
        : 'Sesi telah berakhir atau akun dinonaktifkan. Silakan masuk kembali.';

    // Antrean sinkronisasi lokal (Modul 3) sengaja TIDAK dihapus saat 401
    // agar data offline tetap aman dan dapat dikirim ulang setelah login kembali.
    if (state.user != null || state.isLoading) {
      state = AuthState(
        isLoading: false,
        user: null,
        expiresAt: null,
        error: message,
      );
    }
  }

  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);
    final hasToken = await _authService.hasStoredToken();
    if (!hasToken) {
      state = AuthState(isLoading: false, user: null, expiresAt: null);
      return;
    }

    if (await _authService.isTokenExpiredLocally()) {
      await _authService.clearLocalSession();
      state = AuthState(
        isLoading: false,
        user: null,
        expiresAt: null,
        error: 'Sesi login telah kedaluwarsa. Silakan masuk kembali.',
      );
      return;
    }

    final expiresAt = await _authService.getSavedExpiresAt();
    final user = await _authService.getMe();
    if (user != null) {
      state = AuthState(
        isLoading: false,
        user: user,
        expiresAt: expiresAt,
        error: null,
      );
      _resumeOfflineSyncInBackground();
    } else {
      state = AuthState(
        isLoading: false,
        user: null,
        expiresAt: null,
        error: state.error,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authService.login(email, password);

    if (result['success'] == true) {
      state = AuthState(
        isLoading: false,
        user: result['user'] as UserModel?,
        expiresAt: result['expires_at'] as DateTime?,
        error: null,
      );
      _resumeOfflineSyncInBackground();
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result['message']?.toString(),
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _authService.logout();
    state = AuthState(isLoading: false, user: null, expiresAt: null);
  }

  void _resumeOfflineSyncInBackground() {
    unawaited(
      OfflineSyncService().processQueue().catchError((_) {}),
    );
  }
}
