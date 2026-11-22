import 'package:dio/dio.dart';
import '../models/perkawinan_model.dart';
import 'api_service.dart';
import 'offline_sync_service.dart';

class PerkawinanService {
  final ApiService _apiService = ApiService();
  final OfflineSyncService _syncService = OfflineSyncService();

  Future<Map<String, dynamic>> getRiwayatPerkawinan({
    String? cursor,
    int limit = 20,
    int? sireId,
    int? damId,
    bool? sudahMelahirkan,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/perkawinan',
        queryParameters: {
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          'limit': limit,
          'sire_id': ?sireId,
          'dam_id': ?damId,
          'sudah_melahirkan': ?sudahMelahirkan,
        },
      );

      if (response.data is Map && response.data['success'] == true) {
        final List<dynamic> rawData = response.data['data'] ?? [];
        final perkawinans = rawData
            .map(
              (e) => PerkawinanModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();

        if (cursor == null &&
            sireId == null &&
            damId == null &&
            sudahMelahirkan == null) {
          try {
            await _syncService.cachePerkawinanList(rawData);
          } catch (_) {}
        }

        return {
          'success': true,
          'data': perkawinans,
          'meta': response.data['meta'],
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)
                ?.toString() ??
            'Gagal mengambil data perkawinan',
      };
    } on DioException catch (e) {
      if ((e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.unknown ||
              e.type == DioExceptionType.connectionError) &&
          cursor == null &&
          sireId == null &&
          damId == null &&
          sudahMelahirkan == null) {
        final cachedData = await _syncService.getCachedPerkawinanList();
        final perkawinans = cachedData
            .map(
              (e) => PerkawinanModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
        return {
          'success': true,
          'data': perkawinans,
          'meta': {'has_more': false, 'next_cursor': null},
          'is_offline': true,
        };
      }
      return _handleError(e, 'Gagal mengambil data perkawinan');
    }
  }

  Future<Map<String, dynamic>> deklarasiPerkawinan(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _apiService.dio.post('/perkawinan', data: data);
      if ((response.data is Map && response.data['success'] == true) ||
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
            'Gagal mencatat perkawinan',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.unknown ||
          e.type == DioExceptionType.connectionError) {
        final queued = await _syncService.enqueueRequest(
          '/perkawinan',
          'POST',
          data,
        );
        if (queued) {
          return {
            'success': true,
            'message': 'Data tersimpan offline dan akan dikirim saat online',
            'is_offline': true,
          };
        }
        return {
          'success': false,
          'message': 'Tidak dapat menyimpan antrean offline pada web.',
        };
      }
      return _handleError(e, 'Gagal mencatat perkawinan');
    }
  }

  Future<Map<String, dynamic>> laporkanKelahiran(
    int perkawinanId,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _apiService.dio.post(
        '/perkawinan/$perkawinanId/laporkan-kelahiran',
        data: data,
      );
      if ((response.data is Map && response.data['success'] == true) ||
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
            'Gagal melaporkan kelahiran',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.unknown ||
          e.type == DioExceptionType.connectionError) {
        final queued = await _syncService.enqueueRequest(
          '/perkawinan/$perkawinanId/laporkan-kelahiran',
          'POST',
          data,
        );
        if (queued) {
          return {
            'success': true,
            'message': 'Laporan kelahiran tersimpan offline',
            'is_offline': true,
          };
        }
        return {
          'success': false,
          'message': 'Tidak dapat menyimpan antrean offline pada web.',
        };
      }
      return _handleError(e, 'Gagal melaporkan kelahiran');
    }
  }

  Map<String, dynamic> _handleError(DioException e, String fallback) {
    final data = e.response?.data;
    final statusCode = e.response?.statusCode;
    String msg = e.message ?? fallback;
    Map<String, dynamic>? errors;
    if (data is Map) {
      if (data['message'] != null) msg = data['message'].toString();
      if (data['errors'] is Map) {
        errors = Map<String, dynamic>.from(data['errors']);
      }
    }
    return {
      'success': false,
      'message': msg,
      'errors': errors,
      'status_code': statusCode,
    };
  }
}
