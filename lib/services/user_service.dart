import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class UserService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getUsers({
    String? cursor,
    int limit = 20,
    String? role,
    String? status,
    String? search,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/users',
        queryParameters: {
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          'limit': limit,
          if (role != null && role.isNotEmpty && role != 'semua') 'role': role,
          if (status != null && status.isNotEmpty && status != 'semua')
            'status': status,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
      );

      if (response.data is Map && response.data['success'] == true) {
        final List<dynamic> rawData = response.data['data'] ?? [];
        final users = rawData
            .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        final meta = response.data['meta'];

        return {
          'success': true,
          'data': users,
          'meta': meta,
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null) ??
            'Gagal mengambil data pengguna',
      };
    } on DioException catch (e) {
      return _handleError(e, 'Gagal mengambil data pengguna');
    }
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.dio.post('/users', data: data);
      if (response.data is Map && response.data['success'] == true) {
        return {
          'success': true,
          'data': response.data['data'] != null
              ? UserModel.fromJson(
                  Map<String, dynamic>.from(response.data['data'] as Map),
                )
              : null,
          'message': response.data['message'] ?? 'Pengguna berhasil ditambahkan',
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null) ??
            'Gagal menambah pengguna',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      return _handleError(e, 'Gagal menambah pengguna');
    }
  }

  Future<Map<String, dynamic>> updateUser(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _apiService.dio.put('/users/$id', data: data);
      if (response.data is Map && response.data['success'] == true) {
        return {
          'success': true,
          'data': response.data['data'] != null
              ? UserModel.fromJson(
                  Map<String, dynamic>.from(response.data['data'] as Map),
                )
              : null,
          'message':
              response.data['message'] ?? 'Data pengguna berhasil diperbarui',
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null) ??
            'Gagal mengubah pengguna',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      return _handleError(e, 'Gagal mengubah pengguna');
    }
  }

  Future<Map<String, dynamic>> resetPassword(int id, String newPassword) async {
    try {
      final response = await _apiService.dio.post(
        '/users/$id/reset-password',
        data: {'password': newPassword},
      );
      if (response.data is Map && response.data['success'] == true) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Password berhasil direset',
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null) ??
            'Gagal mereset password',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      return _handleError(e, 'Gagal mereset password');
    }
  }

  Map<String, dynamic> _handleError(DioException e, String fallback) {
    final data = e.response?.data;
    final statusCode = e.response?.statusCode;
    String errorMsg = e.message ?? fallback;
    Map<String, dynamic>? errors;
    if (data is Map) {
      if (data['message'] != null) errorMsg = data['message'].toString();
      if (data['errors'] is Map) {
        errors = Map<String, dynamic>.from(data['errors']);
      }
    }
    return {
      'success': false,
      'message': errorMsg,
      'errors': errors,
      'status_code': statusCode,
    };
  }
}
