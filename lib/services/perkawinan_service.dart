import 'package:dio/dio.dart';
import '../models/perkawinan_model.dart';
import 'api_service.dart';
import 'offline_sync_service.dart';

class PerkawinanService {
  final ApiService _apiService = ApiService();
  final OfflineSyncService _syncService = OfflineSyncService();

  Future<Map<String, dynamic>> getRiwayatPerkawinan() async {
    try {
      final response = await _apiService.dio.get('/perkawinan');

      if (response.data['success'] == true) {
        final List<dynamic> rawData = response.data['data'];
        final perkawinans = rawData.map((e) => PerkawinanModel.fromJson(e)).toList();
        
        await _syncService.cachePerkawinanList(rawData);

        return {
          'success': true,
          'data': perkawinans,
        };
      }
      return {'success': false, 'message': 'Gagal mengambil data perkawinan'};
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.unknown) {
        final cachedData = await _syncService.getCachedPerkawinanList();
        final perkawinans = cachedData.map((e) => PerkawinanModel.fromJson(e)).toList();
        return {
          'success': true,
          'data': perkawinans,
          'is_offline': true,
        };
      }
      return {'success': false, 'message': e.message};
    }
  }

  Future<Map<String, dynamic>> deklarasiPerkawinan(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.dio.post('/perkawinan', data: data);
      if (response.data['success'] == true || response.statusCode == 201) {
        return {'success': true, 'data': response.data['data']};
      }
      return {'success': false, 'message': response.data['message'] ?? 'Gagal mencatat perkawinan'};
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.unknown) {
        final queued = await _syncService.enqueueRequest('/perkawinan', 'POST', data);
        if (queued) {
          return {'success': true, 'message': 'Data tersimpan offline dan akan dikirim saat online', 'is_offline': true};
        }
        return {'success': false, 'message': 'Tidak dapat menyimpan antrean offline pada web.'};
      }
      return {'success': false, 'message': e.response?.data['message'] ?? e.message};
    }
  }

  Future<Map<String, dynamic>> laporkanKelahiran(int perkawinanId, Map<String, dynamic> data) async {
    try {
      final response = await _apiService.dio.post('/perkawinan/$perkawinanId/laporkan-kelahiran', data: data);
      if (response.data['success'] == true || response.statusCode == 201) {
        return {'success': true, 'data': response.data['data']};
      }
      return {'success': false, 'message': response.data['message'] ?? 'Gagal melaporkan kelahiran'};
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.unknown) {
        final queued = await _syncService.enqueueRequest('/perkawinan/$perkawinanId/laporkan-kelahiran', 'POST', data);
        if (queued) {
          return {'success': true, 'message': 'Laporan kelahiran tersimpan offline', 'is_offline': true};
        }
        return {'success': false, 'message': 'Tidak dapat menyimpan antrean offline pada web.'};
      }
      return {'success': false, 'message': e.response?.data['message'] ?? e.message};
    }
  }
}
