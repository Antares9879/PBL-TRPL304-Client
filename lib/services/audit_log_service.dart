import 'package:dio/dio.dart';

import '../models/audit_log_model.dart';
import 'api_service.dart';

class AuditLogService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getAuditLogs({
    String? cursor,
    int limit = 20,
    String? action,
    String? objectTable,
    int? actorUserId,
    String? result,
    String? tanggalDari,
    String? tanggalSampai,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/audit-log',
        queryParameters: {
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          'limit': limit,
          if (action != null && action.trim().isNotEmpty)
            'action': action.trim(),
          if (objectTable != null && objectTable.trim().isNotEmpty)
            'object_table': objectTable.trim(),
          'actor_user_id': ?actorUserId,
          if (result != null && result.trim().isNotEmpty)
            'result': result.trim(),
          if (tanggalDari != null && tanggalDari.trim().isNotEmpty)
            'tanggal_dari': tanggalDari.trim(),
          if (tanggalSampai != null && tanggalSampai.trim().isNotEmpty)
            'tanggal_sampai': tanggalSampai.trim(),
        },
      );

      if (response.data is Map && response.data['success'] == true) {
        final List<dynamic> rawData = response.data['data'] ?? [];
        final logs = rawData
            .map(
              (e) => AuditLogModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
        return {
          'success': true,
          'data': logs,
          'meta': response.data['meta'],
        };
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)
                ?.toString() ??
            'Gagal mengambil audit log',
        'errors': response.data is Map ? response.data['errors'] : null,
      };
    } on DioException catch (e) {
      final data = e.response?.data;
      final statusCode = e.response?.statusCode;
      String msg;
      if (data is Map && data['message'] != null) {
        msg = data['message'].toString();
      } else if (statusCode == 403) {
        msg = 'Anda tidak memiliki akses untuk melihat Audit Log.';
      } else if (statusCode == 422) {
        msg = 'Parameter filter atau rentang tanggal audit log tidak valid.';
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        msg = 'Waktu koneksi habis saat memuat audit log.';
      } else if (e.type == DioExceptionType.connectionError) {
        msg = 'Tidak dapat terhubung ke server untuk memuat audit log.';
      } else {
        msg = 'Terjadi kesalahan jaringan saat memuat audit log.';
      }
      return {
        'success': false,
        'message': msg,
        'errors': data is Map ? data['errors'] : null,
        'status_code': statusCode,
      };
    }
  }
}
