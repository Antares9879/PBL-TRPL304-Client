import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../models/domba_model.dart';
import '../models/pedigree_model.dart';
import 'api_service.dart';
import 'offline_sync_service.dart';

class DombaService {
  final ApiService _apiService = ApiService();
  final OfflineSyncService _syncService = OfflineSyncService();

  Future<Map<String, dynamic>> getDaftarDomba({
    String? cursor,
    int limit = 20,
    String? search,
    String? jenisKelamin,
    String? status,
    String? statusVerifikasi,
    String? ras,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/domba',
        queryParameters: {
          'cursor': ?cursor,
          'limit': limit,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (jenisKelamin != null && jenisKelamin.trim().isNotEmpty)
            'jenis_kelamin': jenisKelamin.trim(),
          if (status != null && status.trim().isNotEmpty)
            'status': status.trim(),
          if (statusVerifikasi != null && statusVerifikasi.trim().isNotEmpty)
            'status_verifikasi': statusVerifikasi.trim(),
          if (ras != null && ras.trim().isNotEmpty)
            'ras': ras.trim(),
        },
      );

      if (response.data['success'] == true) {
        final List<dynamic> rawData = response.data['data'];
        final dombas = rawData.map((e) => DombaModel.fromJson(e)).toList();
        final meta = response.data['meta'];

        if (cursor == null &&
            (search == null || search.trim().isEmpty) &&
            jenisKelamin == null &&
            status == null &&
            statusVerifikasi == null &&
            ras == null) {
          try {
            await _syncService.cacheDombaList(rawData);
          } catch (error, stackTrace) {
            debugPrint('Gagal menyimpan cache data domba: $error');
            debugPrintStack(stackTrace: stackTrace);
          }
        }

        return {'success': true, 'data': dombas, 'meta': meta};
      }
      return {'success': false, 'message': 'Gagal mengambil data'};
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.unknown) {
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
          'data': DombaModel.fromJson(response.data['data']),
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
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal menambah data',
      };
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.unknown) {
        // Masukkan ke Queue jika offline
        final queued = await _syncService.enqueueRequest(
          '/domba',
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
      return {
        'success': false,
        'message': e.response?.data['message'] ?? e.message,
      };
    }
  }

  Future<Map<String, dynamic>> verifyDomba(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _apiService.dio.post(
        '/domba/$id/verify',
        data: data,
      );
      if (response.data['success'] == true) {
        return {'success': true, 'data': response.data['data']};
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal verifikasi',
        'errors': response.data['errors'],
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? e.message,
        'errors': e.response?.data['errors'],
      };
    }
  }

  Future<Map<String, dynamic>> bulkVerifyDomba(List<int> ids) async {
    try {
      final response = await _apiService.dio.post(
        '/domba/bulk-verify',
        data: {'ids': ids},
      );
      if (response.data['success'] == true) {
        return {
          'success': true,
          'data': response.data['data'],
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal verifikasi massal',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? e.message,
      };
    }
  }

  Future<Map<String, dynamic>> updateDomba(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      debugPrint('[DombaService] Updating domba $id with data: $data');
      final response = await _apiService.dio.put(
        '/domba/$id',
        data: data,
      );
      debugPrint('[DombaService] Update response: ${response.data}');
      if (response.data['success'] == true) {
        return {'success': true, 'data': response.data['data']};
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal mengupdate data',
        'errors': response.data['errors'],
      };
    } on DioException catch (e) {
      debugPrint('[DombaService] Update error: ${e.response?.data}');
      final resData = e.response?.data;
      return {
        'success': false,
        'message': (resData is Map && resData['message'] != null)
            ? resData['message'].toString()
            : (e.message ?? 'Gagal mengupdate data'),
        'errors': resData is Map ? resData['errors'] : null,
      };
    }
  }

  Future<Map<String, dynamic>> deactivateDomba(
    int id, {
    String? alasan,
  }) async {
    try {
      final response = await _apiService.dio.post(
        '/domba/$id/deactivate',
        data: alasan != null ? {'alasan': alasan} : {},
      );
      if (response.data['success'] == true) {
        return {'success': true, 'data': response.data['data']};
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal menonaktifkan domba',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? e.message,
      };
    }
  }

  Future<Map<String, dynamic>> getPedigree(
    int id, {
    String arah = 'leluhur',
    int kedalaman = 4,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/domba/$id/pedigree',
        queryParameters: {
          'arah': arah,
          'kedalaman': kedalaman,
        },
      );
      if (response.data['success'] == true) {
        return {
          'success': true,
          'data': PedigreeResponse.fromJson(response.data),
        };
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal mengambil data pedigree',
      };
    } on DioException catch (e) {
      return {
        'success': false,
        'message': e.response?.data['message'] ?? e.message,
      };
    }
  }

  Future<Map<String, dynamic>> importDombaCsv({
    String? filePath,
    Uint8List? bytes,
    required String fileName,
  }) async {
    try {
      final MultipartFile multipartFile;
      if (bytes != null && (kIsWeb || filePath == null || filePath.isEmpty)) {
        multipartFile = MultipartFile.fromBytes(bytes, filename: fileName);
      } else if (filePath != null && filePath.isNotEmpty) {
        multipartFile = await MultipartFile.fromFile(filePath, filename: fileName);
      } else {
        return {
          'success': false,
          'message': 'File CSV tidak dapat dibaca.',
        };
      }

      final formData = FormData.fromMap({'file': multipartFile});
      final response = await _apiService.dio.post(
        '/domba/import',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      if (response.data is Map && response.data['success'] == true) {
        return {
          'success': true,
          'data': response.data['data'],
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)
                ?.toString() ??
            'Gagal mengunggah file CSV',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      final data = e.response?.data;
      return {
        'success': false,
        'message': (data is Map && data['message'] != null)
            ? data['message'].toString()
            : (e.message ?? 'Terjadi kesalahan saat mengunggah CSV'),
        'errors': data is Map ? data['errors'] : null,
      };
    }
  }

  Future<Map<String, dynamic>> getImportStatus(String jobId) async {
    try {
      final response = await _apiService.dio.get('/domba/import/$jobId/status');
      if (response.data is Map && response.data['success'] == true) {
        return {
          'success': true,
          'data': response.data['data'],
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)
                ?.toString() ??
            'Gagal memeriksa status import',
      };
    } on DioException catch (e) {
      final data = e.response?.data;
      return {
        'success': false,
        'message': (data is Map && data['message'] != null)
            ? data['message'].toString()
            : (e.message ?? 'Gagal memeriksa status import'),
      };
    }
  }

  Future<Map<String, dynamic>> getImportErrors(String jobId) async {
    try {
      final response = await _apiService.dio.get('/domba/import/$jobId/errors');
      if (response.data is Map && response.data['success'] == true) {
        return {
          'success': true,
          'data': response.data['data'],
          'meta': response.data['meta'],
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)
                ?.toString() ??
            'Gagal mengambil daftar error import',
      };
    } on DioException catch (e) {
      final data = e.response?.data;
      return {
        'success': false,
        'message': (data is Map && data['message'] != null)
            ? data['message'].toString()
            : (e.message ?? 'Gagal mengambil daftar error import'),
      };
    }
  }
}
