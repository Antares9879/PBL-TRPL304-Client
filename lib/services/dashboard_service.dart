import 'package:dio/dio.dart';
import 'api_service.dart';

class DashboardSummary {
  final int totalDomba;
  final int breedingStockAktif;
  final int pendingVerifikasi;
  final int kelengkapanSilsilahPersen;
  final int pasanganBerisikoTerdeteksi;

  const DashboardSummary({
    required this.totalDomba,
    required this.breedingStockAktif,
    required this.pendingVerifikasi,
    required this.kelengkapanSilsilahPersen,
    required this.pasanganBerisikoTerdeteksi,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalDomba: _parseInt(json['total_domba']),
      breedingStockAktif: _parseInt(json['breeding_stock_aktif']),
      pendingVerifikasi: _parseInt(json['pending_verifikasi']),
      kelengkapanSilsilahPersen: _parseInt(json['kelengkapan_silsilah_persen']),
      pasanganBerisikoTerdeteksi:
          _parseInt(json['pasangan_berisiko_terdeteksi']),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    if (val is num) return val.round();
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }
}

class DashboardService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getSummary() async {
    try {
      final response = await _apiService.dio.get('/dashboard/summary');
      if (response.data is Map && response.data['success'] == true) {
        final raw = response.data['data'];
        if (raw is Map) {
          return {
            'success': true,
            'data': DashboardSummary.fromJson(Map<String, dynamic>.from(raw)),
          };
        }
      }
      return {
        'success': false,
        'message': (response.data is Map ? response.data['message'] : null)
                ?.toString() ??
            'Gagal mengambil ringkasan dashboard',
      };
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : (e.message ?? 'Terjadi kesalahan jaringan');
      return {'success': false, 'message': msg};
    }
  }
}
