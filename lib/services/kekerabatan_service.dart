import 'package:dio/dio.dart';
import 'api_service.dart';

class KekerabatanService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> checkKekerabatan(int dombaA, int dombaB) async {
    try {
      final response = await _apiService.dio.get('/kekerabatan/check', queryParameters: {
        'domba_a': dombaA,
        'domba_b': dombaB,
      });

      if (response.data['success'] == true) {
        return {
          'success': true,
          'data': response.data['data'],
          'meta': response.data['meta'],
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal mengecek kekerabatan',
      };
    } on DioException catch (e) {
      final errorMsg = (e.response?.data is Map && e.response?.data['message'] != null)
          ? e.response?.data['message']
          : (e.message ?? 'Terjadi kesalahan jaringan');
      return {'success': false, 'message': errorMsg};
    }
  }

  Future<Map<String, dynamic>> recommendKekerabatan(int dombaId, {String mode = 'kekerabatan', String? profil, String? cursor, int limit = 20}) async {
    try {
      final response = await _apiService.dio.get('/kekerabatan/recommend/$dombaId', queryParameters: {
        'mode': mode,
        if (profil != null) 'profil': profil,
        if (cursor != null) 'cursor': cursor,
        'limit': limit,
      });

      if (response.data['success'] == true) {
        return {
          'success': true,
          'data': response.data['data'],
          'meta': response.data['meta'],
        };
      }
      return {'success': false, 'message': 'Gagal mengambil rekomendasi'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.message};
    }
  }
}
