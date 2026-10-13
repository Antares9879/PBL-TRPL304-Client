import 'package:dio/dio.dart';
import '../models/performa_model.dart';
import 'api_service.dart';

class PerformaService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getRiwayatPerforma(int dombaId) async {
    try {
      final response = await _apiService.dio.get('/performa', queryParameters: {
        'domba_id': dombaId,
      });

      if (response.data['success'] == true) {
        final List<dynamic> rawData = response.data['data'];
        final performas = rawData.map((e) => PerformaModel.fromJson(e)).toList();

        return {
          'success': true,
          'data': performas,
        };
      }
      return {'success': false, 'message': 'Gagal mengambil riwayat performa'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.message};
    }
  }

  Future<Map<String, dynamic>> tambahPerforma(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.dio.post('/performa', data: data);
      if (response.data['success'] == true || response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'data': response.data['data']};
      }
      return {'success': false, 'message': response.data['message'] ?? 'Gagal menambah data performa'};
    } on DioException catch (e) {
      return {'success': false, 'message': e.response?.data['message'] ?? e.message};
    }
  }
}
