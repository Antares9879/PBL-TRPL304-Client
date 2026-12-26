import 'dart:convert';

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
            if (kDebugMode) {
              debugPrint('Gagal menyimpan cache data domba: $error');
              debugPrintStack(stackTrace: stackTrace);
            }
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
        'errors': response.data['errors'],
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
        'errors': e.response?.data is Map ? e.response?.data['errors'] : null,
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
      if (kDebugMode) {
        debugPrint('[DombaService] Updating domba $id with data: $data');
      }
      final response = await _apiService.dio.put(
        '/domba/$id',
        data: data,
      );
      if (kDebugMode) {
        debugPrint('[DombaService] Update response: ${response.data}');
      }
      if (response.data['success'] == true) {
        return {'success': true, 'data': response.data['data']};
      }
      return {
        'success': false,
        'message': response.data['message'] ?? 'Gagal mengupdate data',
        'errors': response.data['errors'],
      };
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint('[DombaService] Update error: ${e.response?.data}');
      }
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

  /// Mengunduh template impor resmi (XLSX) dari server.
  Future<Map<String, dynamic>> downloadImportTemplate() async {
    try {
      final response = await _apiService.dio.get<List<int>>(
        '/domba/import/template',
        options: Options(responseType: ResponseType.bytes),
      );

      final rawBytes = response.data;
      if (response.statusCode == 200 &&
          rawBytes != null &&
          rawBytes.isNotEmpty) {
        final fileName = _extractFileNameFromDisposition(
              response.headers.value('content-disposition'),
            ) ??
            'template-import-domba.xlsx';
        return {
          'success': true,
          'bytes': Uint8List.fromList(rawBytes),
          'fileName': fileName,
          'status_code': response.statusCode,
        };
      }

      return {
        'success': false,
        'message': 'Template impor kosong atau tidak valid dari server.',
        'status_code': response.statusCode,
      };
    } on DioException catch (e) {
      final parsed = _extractErrorFromBytesOrMap(
        e.response?.data,
        statusCode: e.response?.statusCode,
        defaultMessage: _friendlyNetworkMessage(
          e,
          fallback: 'Gagal mengunduh template impor dari server.',
        ),
      );
      return {
        'success': false,
        'message': parsed['message'],
        'errors': parsed['errors'],
        'status_code': e.response?.statusCode,
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat mengunduh template impor.',
        'status_code': null,
      };
    }
  }

  /// Mengunggah file XLSX atau CSV untuk proses impor massal domba (async job).
  Future<Map<String, dynamic>> importDombaFile({
    String? filePath,
    Uint8List? bytes,
    required String fileName,
  }) async {
    try {
      final MultipartFile multipartFile;
      if (bytes != null && (kIsWeb || filePath == null || filePath.isEmpty)) {
        multipartFile = MultipartFile.fromBytes(bytes, filename: fileName);
      } else if (!kIsWeb && filePath != null && filePath.isNotEmpty) {
        multipartFile = await MultipartFile.fromFile(filePath, filename: fileName);
      } else if (bytes != null) {
        multipartFile = MultipartFile.fromBytes(bytes, filename: fileName);
      } else {
        return {
          'success': false,
          'message': 'File tidak dapat dibaca untuk diunggah.',
          'errors': null,
          'status_code': null,
        };
      }

      final formData = FormData.fromMap({'file': multipartFile});
      final response = await _apiService.dio.post(
        '/domba/import',
        data: formData,
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        return {
          'success': true,
          'data': body['data'],
          'message': body['message'],
          'status_code': response.statusCode,
        };
      }

      final parsed = _extractErrorFromBytesOrMap(
        body,
        statusCode: response.statusCode,
        defaultMessage: 'Gagal memulai proses impor data domba.',
      );
      return {
        'success': false,
        'message': parsed['message'],
        'errors': parsed['errors'],
        'status_code': response.statusCode,
      };
    } on DioException catch (e) {
      final parsed = _extractErrorFromBytesOrMap(
        e.response?.data,
        statusCode: e.response?.statusCode,
        defaultMessage: _friendlyNetworkMessage(
          e,
          fallback: 'Gagal mengunggah file impor ke server.',
        ),
      );
      return {
        'success': false,
        'message': parsed['message'],
        'errors': parsed['errors'],
        'status_code': e.response?.statusCode,
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat menyiapkan unggahan file.',
        'errors': null,
        'status_code': null,
      };
    }
  }

  /// Memeriksa progres dan status terbaru job impor domba.
  Future<Map<String, dynamic>> getImportStatus(String jobId) async {
    try {
      final response = await _apiService.dio.get('/domba/import/$jobId/status');
      final body = response.data;
      if (body is Map && body['success'] == true) {
        return {
          'success': true,
          'data': body['data'],
          'status_code': response.statusCode,
        };
      }

      final parsed = _extractErrorFromBytesOrMap(
        body,
        statusCode: response.statusCode,
        defaultMessage: 'Gagal memeriksa status impor.',
      );
      return {
        'success': false,
        'message': parsed['message'],
        'errors': parsed['errors'],
        'status_code': response.statusCode,
      };
    } on DioException catch (e) {
      final parsed = _extractErrorFromBytesOrMap(
        e.response?.data,
        statusCode: e.response?.statusCode,
        defaultMessage: _friendlyNetworkMessage(
          e,
          fallback: 'Gagal memantau status impor di server.',
        ),
      );
      return {
        'success': false,
        'message': parsed['message'],
        'errors': parsed['errors'],
        'status_code': e.response?.statusCode,
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat memeriksa status impor.',
        'errors': null,
        'status_code': null,
      };
    }
  }

  /// Mengambil daftar baris gagal dari endpoint detail galat impor.
  Future<Map<String, dynamic>> getImportErrors(String jobId) async {
    try {
      final response = await _apiService.dio.get('/domba/import/$jobId/errors');
      final body = response.data;
      if (body is Map && body['success'] == true) {
        final payload = body['data'];
        int? gagal;
        List<Map<String, dynamic>> items = const [];

        if (payload is Map) {
          final gagalRaw = payload['gagal'];
          if (gagalRaw is int) {
            gagal = gagalRaw;
          } else if (gagalRaw != null) {
            gagal = int.tryParse(gagalRaw.toString());
          }

          final rawErrors = payload['errors'];
          if (rawErrors is List) {
            items = rawErrors
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
          }
        } else if (payload is List) {
          items = payload
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }

        return {
          'success': true,
          'data': items,
          'gagal': ?gagal,
          'meta': body['meta'],
          'status_code': response.statusCode,
        };
      }

      final parsed = _extractErrorFromBytesOrMap(
        body,
        statusCode: response.statusCode,
        defaultMessage: 'Gagal mengambil detail baris gagal impor.',
      );
      return {
        'success': false,
        'message': parsed['message'],
        'errors': parsed['errors'],
        'status_code': response.statusCode,
      };
    } on DioException catch (e) {
      final parsed = _extractErrorFromBytesOrMap(
        e.response?.data,
        statusCode: e.response?.statusCode,
        defaultMessage: _friendlyNetworkMessage(
          e,
          fallback: 'Gagal mengambil detail baris gagal impor.',
        ),
      );
      return {
        'success': false,
        'message': parsed['message'],
        'errors': parsed['errors'],
        'status_code': e.response?.statusCode,
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat memuat daftar baris gagal.',
        'errors': null,
        'status_code': null,
      };
    }
  }

  String? _extractFileNameFromDisposition(String? header) {
    if (header == null || header.trim().isEmpty) return null;
    final utf8Match = RegExp(
      r"filename\*=UTF-8''([^;\r\n]+)",
      caseSensitive: false,
    ).firstMatch(header);
    if (utf8Match != null) {
      final decoded = Uri.decodeComponent(utf8Match.group(1)!.trim());
      if (decoded.isNotEmpty) return decoded;
    }

    final plainMatch = RegExp(
      r'filename="?([^";\r\n]+)"?',
      caseSensitive: false,
    ).firstMatch(header);
    if (plainMatch != null) {
      final name = plainMatch.group(1)!.trim();
      if (name.isNotEmpty) return name;
    }
    return null;
  }

  Map<String, dynamic> _extractErrorFromBytesOrMap(
    dynamic rawData, {
    int? statusCode,
    required String defaultMessage,
  }) {
    dynamic decoded = rawData;
    if (rawData is List<int>) {
      try {
        decoded = jsonDecode(utf8.decode(rawData));
      } catch (_) {
        decoded = null;
      }
    }

    if (decoded is Map) {
      final msgRaw = decoded['message']?.toString().trim();
      final errorsRaw = decoded['errors'];
      final errorsMap =
          errorsRaw is Map ? Map<String, dynamic>.from(errorsRaw) : null;
      return {
        'message':
            (msgRaw != null && msgRaw.isNotEmpty) ? msgRaw : defaultMessage,
        'errors': errorsMap,
      };
    }

    if (statusCode == 401) {
      return {
        'message': 'Sesi login telah berakhir. Silakan masuk kembali.',
        'errors': null,
      };
    }
    if (statusCode == 403) {
      return {
        'message': 'Akses ditolak. Fitur impor hanya tersedia untuk Admin.',
        'errors': null,
      };
    }
    if (statusCode != null && statusCode >= 500) {
      return {
        'message': 'Server mengalami gangguan. Coba beberapa saat lagi.',
        'errors': null,
      };
    }

    return {'message': defaultMessage, 'errors': null};
  }

  String _friendlyNetworkMessage(DioException e, {required String fallback}) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Waktu koneksi ke server habis. Periksa jaringan Anda.';
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
      case DioExceptionType.cancel:
        return 'Permintaan dibatalkan.';
      default:
        return fallback;
    }
  }
}
