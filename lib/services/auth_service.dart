import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _expiresAtKey = 'auth_expires_at';

  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.data is Map && response.data['success'] == true) {
        final data = response.data['data'];
        if (data is! Map || data['token'] == null || data['user'] is! Map) {
          return {'success': false, 'message': 'Format response tidak sesuai'};
        }

        final token = data['token'].toString();
        final expiresAtRaw = data['expires_at']?.toString();
        final expiresAt = expiresAtRaw != null
            ? DateTime.tryParse(expiresAtRaw)?.toUtc()
            : null;
        final user = UserModel.fromJson(
          Map<String, dynamic>.from(data['user'] as Map),
        );

        // Simpan token beserta waktu kedaluwarsanya (expires_at dari server).
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
        if (expiresAtRaw != null && expiresAtRaw.isNotEmpty) {
          await prefs.setString(_expiresAtKey, expiresAtRaw);
        } else {
          await prefs.remove(_expiresAtKey);
        }

        return {
          'success': true,
          'user': user,
          'expires_at': expiresAt,
        };
      }
      return {'success': false, 'message': 'Format response tidak sesuai'};
    } on DioException catch (e) {
      final activeUrl = e.requestOptions.baseUrl.isNotEmpty
          ? e.requestOptions.baseUrl
          : await ApiService.getActiveBaseUrl();
      String message = 'Terjadi kesalahan koneksi ke $activeUrl';
      final statusCode = e.response?.statusCode;
      if (e.response != null) {
        if (e.response?.data is Map &&
            (e.response!.data as Map)['message'] != null) {
          message = (e.response!.data as Map)['message'].toString();
        } else if (statusCode == 401) {
          message = 'Kredensial tidak valid';
        } else if (statusCode == 403) {
          message = 'Akun dinonaktifkan';
        } else if (statusCode == 422) {
          message = 'Input tidak valid';
        } else if (statusCode == 429) {
          message = 'Terlalu banyak percobaan, coba lagi nanti';
        } else if (statusCode != null) {
          message = 'Server mengembalikan HTTP $statusCode dari $activeUrl.';
        }
      } else {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          message =
              'Koneksi ke server timeout ($activeUrl). Periksa koneksi internet Anda.';
        } else if (e.type == DioExceptionType.badCertificate) {
          message =
              'Verifikasi sertifikat SSL/TLS gagal saat menghubungi $activeUrl.';
        } else if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.unknown) {
          message =
              'Gagal terhubung ke server API ($activeUrl). Periksa koneksi internet dan pengaturan URL server.';
        }
      }
      return {
        'success': false,
        'message': message,
        'status_code': statusCode,
      };
    }
  }

  Future<bool> hasStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<DateTime?> getSavedExpiresAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_expiresAtKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<bool> isTokenExpiredLocally() async {
    final expiresAt = await getSavedExpiresAt();
    if (expiresAt == null) return false;
    return !DateTime.now().toUtc().isBefore(expiresAt);
  }

  Future<void> clearLocalSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_expiresAtKey);
  }

  Future<UserModel?> getMe() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token == null || token.isEmpty) return null;

      if (await isTokenExpiredLocally()) {
        await clearLocalSession();
        return null;
      }

      final response = await _apiService.dio.get('/auth/me');
      if (response.data is Map && response.data['success'] == true) {
        return UserModel.fromJson(
          Map<String, dynamic>.from(response.data['data'] as Map),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String passwordLama,
    required String passwordBaru,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/auth/change-password',
        data: {
          'password_lama': passwordLama,
          'password_baru': passwordBaru,
        },
      );
      if (response.data is Map && response.data['success'] == true) {
        return {
          'success': true,
          'message': response.data['message']?.toString() ?? 'Password berhasil diubah.',
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)?.toString() ??
            'Gagal mengubah password.',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      final data = e.response?.data;
      final statusCode = e.response?.statusCode;
      String message = e.message ?? 'Terjadi kesalahan jaringan';
      Map<String, dynamic>? errors;
      if (data is Map) {
        if (data['message'] != null) message = data['message'].toString();
        if (data['errors'] is Map) errors = Map<String, dynamic>.from(data['errors']);
      } else if (statusCode == 429) {
        message = 'Terlalu banyak percobaan, silakan coba lagi nanti.';
      }
      return {
        'success': false,
        'message': message,
        'errors': errors,
        'status_code': statusCode,
      };
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.dio.post('/auth/logout');
    } catch (_) {
      // Abaikan error jaringan/401 saat logout; sesi lokal tetap dibersihkan.
    } finally {
      await clearLocalSession();
    }
  }
}
