import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/performa_model.dart';
import 'api_service.dart';
import 'offline_sync_service.dart';

class PerformaService {
  final ApiService _apiService = ApiService();
  final OfflineSyncService _syncService = OfflineSyncService();

  /// Memproses antrean offline saat koneksi tersedia
  Future<void> syncOfflineData() async {
    try {
      await _syncService.processQueue();
    } catch (e) {
      if (kDebugMode) debugPrint('Error saat sync offline data: $e');
    }
  }

  /// Mendapatkan jumlah data pending yang belum disinkronkan
  Future<int> getPendingSyncCount() async {
    try {
      return await _syncService.getPendingCount();
    } catch (e) {
      if (kDebugMode) debugPrint('Error getting pending count: $e');
      return 0;
    }
  }

  Future<Map<String, dynamic>> getRiwayatPerforma(
    int dombaId, {
    String? cursor,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/performa',
        queryParameters: {
          'domba_id': dombaId,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          'limit': limit,
        },
      );

      if (response.data is Map && response.data['success'] == true) {
        final List<dynamic> rawData = response.data['data'] ?? [];
        final performas = rawData
            .map(
              (e) => PerformaModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();

        return {
          'success': true,
          'data': performas,
          'meta': response.data['meta'],
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)
                ?.toString() ??
            'Gagal mengambil riwayat performa',
      };
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : (e.message ?? 'Terjadi kesalahan jaringan');
      return {'success': false, 'message': msg};
    }
  }

  Future<Map<String, dynamic>> tambahPerforma(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.dio.post('/performa', data: data);
      if ((response.data is Map && response.data['success'] == true) ||
          response.statusCode == 200 ||
          response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data is Map ? response.data['data'] : null,
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)
                ?.toString() ??
            'Gagal menambah data performa',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.unknown ||
          e.type == DioExceptionType.connectionError) {
        final queued = await _syncService.enqueueRequest(
          '/performa',
          'POST',
          data,
        );
        if (queued) {
          return {
            'success': true,
            'message': 'Data performa tersimpan offline dan akan dikirim saat online',
            'is_offline': true,
          };
        }
      }
      final resData = e.response?.data;
      return {
        'success': false,
        'message': (resData is Map && resData['message'] != null)
            ? resData['message'].toString()
            : (e.message ?? 'Gagal menambah data performa'),
        'errors': resData is Map ? resData['errors'] : null,
      };
    }
  }
}
