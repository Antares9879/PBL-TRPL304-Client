class PerformaModel {
  final int id;
  final String? clientUuid;
  final int dombaId;
  final String tanggalCatat;
  final double berat;
  final double? bcsScore;
  final String? catatanKesehatan;

  PerformaModel({
    required this.id,
    this.clientUuid,
    required this.dombaId,
    required this.tanggalCatat,
    required this.berat,
    this.bcsScore,
    this.catatanKesehatan,
  });

  factory PerformaModel.fromJson(Map<String, dynamic> json) {
    return PerformaModel(
      id: json['id'],
      clientUuid: json['client_uuid'],
      dombaId: json['domba_id'],
      tanggalCatat: json['tanggal_catat'],
      berat: (json['berat'] as num).toDouble(),
      bcsScore: json['bcs_score'] != null ? (json['bcs_score'] as num).toDouble() : null,
      catatanKesehatan: json['catatan_kesehatan'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_uuid': clientUuid,
      'domba_id': dombaId,
      'tanggal_catat': tanggalCatat,
      'berat': berat,
      'bcs_score': bcsScore,
      'catatan_kesehatan': catatanKesehatan,
    };
  }
}
