import 'package:dio/dio.dart';
import '../models/domba_model.dart';
import 'api_service.dart';
import 'offline_sync_service.dart';

class DombaService {
  final ApiService _apiService = ApiService();
  final OfflineSyncService _syncService = OfflineSyncService();

  Future<Map<String, dynamic>> getDaftarDomba({String? cursor, int limit = 20}) async {
    try {
      final response = await _apiService.dio.get('/domba', queryParameters: {
        if (cursor != null) 'cursor': cursor,
        'limit': limit,
      });

      if (response.data['success'] == true) {
        final List<dynamic> rawData = response.data['data'];
        final dombas = rawData.map((e) => DombaModel.fromJson(e)).toList();
        final meta = response.data['meta'];
        
        if (cursor == null) {
          // Cache hanya halaman pertama (untuk offline mode)
          await _syncService.cacheDombaList(rawData);
        }

        return {
          'success': true,
          'data': dombas,
          'meta': meta,
        };
      }
      return {'success': false, 'message': 'Gagal mengambil data'};
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.unknown) {
        // Fallback ke Cache Offline
        if (cursor == null) {
          final cachedData = await _syncService.getCachedDombaList();
          final dombas = cachedData.map((e) => DombaModel.fromJson(e)).toList();
          return {
            'success': true,
            'data': dombas,
            'meta': {'has_more': false, 'next_cursor': null},
            'is_offline': true,
          };
        }
      }
      return {'success': false, 'message': e.message};
    }
  }

  Future<Map<String, dynamic>> getDetailDomba(int id) async {
    try {
      final response = await _apiService.dio.get('/domba/$id');
      if (response.data['success'] == true) {
        return {
          'success': true,
          'data': DombaModel.fromJson(response.data['data'])
        };
      }
      return {'success': false, 'message': 'Gagal mengambil detail'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.message};
    }
  }

  Future<Map<String, dynamic>> tambahDomba(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.dio.post('/domba', data: data);
      if (response.data['success'] == true) {
        return {'success': true, 'data': response.data['data']};
      }
      return {'success': false, 'message': response.data['message'] ?? 'Gagal menambah data'};
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.unknown) {
        // Masukkan ke Queue jika offline
        await _syncService.enqueueRequest('/domba', 'POST', data);
        return {'success': true, 'message': 'Data tersimpan offline dan akan dikirim saat online', 'is_offline': true};
      }
      return {'success': false, 'message': e.response?.data['message'] ?? e.message};
    }
  }

  Future<Map<String, dynamic>> verifyDomba(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiService.dio.post('/domba/$id/verify', data: data);
      if (response.data['success'] == true) {
        return {'success': true};
      }
      return {'success': false, 'message': 'Gagal verifikasi'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? e.message};
    }
  }
}
