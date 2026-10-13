import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'];
        final token = data['token'];
        final user = UserModel.fromJson(data['user']);

        // Simpan token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);

        return {'success': true, 'user': user};
      }
      return {'success': false, 'message': 'Format response tidak sesuai'};
    } on DioException catch (e) {
      String message = 'Terjadi kesalahan koneksi';
      if (e.response != null) {
        if (e.response?.data is Map && (e.response!.data as Map)['message'] != null) {
          message = (e.response!.data as Map)['message'].toString();
        } else if (e.response!.statusCode == 401) {
          message = 'Email atau password salah';
        } else if (e.response!.statusCode == 422) {
          message = 'Input tidak valid';
        } else if (e.response!.statusCode == 429) {
          message = 'Terlalu banyak percobaan, silakan coba lagi nanti';
        }
      } else {
        if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
          message = 'Koneksi ke server timeout. Periksa server Laravel.';
        } else if (e.type == DioExceptionType.connectionError) {
          message = 'Gagal terhubung ke backend Laravel. Pastikan backend aktif di port 8000.';
        }
      }
      return {'success': false, 'message': message};
    }
  }

  Future<UserModel?> getMe() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) return null;

      final response = await _apiService.dio.get('/auth/me');
      if (response.data['success'] == true) {
        return UserModel.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.dio.post('/auth/logout');
    } catch (e) {
      // Abaikan error saat logout
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    }
  }
}
