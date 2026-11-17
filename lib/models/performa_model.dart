class PerformaModel {
  final int id;
  final String? clientUuid;
  final int dombaId;
  final String tanggalCatat;
  final double? berat;
  final double? bcsScore;
  final String? catatanKesehatan;
  final int? dicatatOleh;
  final String? createdAt;

  PerformaModel({
    required this.id,
    this.clientUuid,
    required this.dombaId,
    required this.tanggalCatat,
    this.berat,
    this.bcsScore,
    this.catatanKesehatan,
    this.dicatatOleh,
    this.createdAt,
  });

  factory PerformaModel.fromJson(Map<String, dynamic> json) {
    return PerformaModel(
      id: json['id'] is int
          ? json['id'] as int
          : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      clientUuid: json['client_uuid']?.toString(),
      dombaId: json['domba_id'] is int
          ? json['domba_id'] as int
          : (int.tryParse(json['domba_id']?.toString() ?? '0') ?? 0),
      tanggalCatat: (json['tanggal_catat'] ?? '').toString(),
      berat: json['berat'] != null ? (json['berat'] as num).toDouble() : null,
      bcsScore: json['bcs_score'] != null
          ? (json['bcs_score'] as num).toDouble()
          : null,
      catatanKesehatan: json['catatan_kesehatan']?.toString(),
      dicatatOleh: json['dicatat_oleh'] is int
          ? json['dicatat_oleh'] as int
          : int.tryParse(json['dicatat_oleh']?.toString() ?? ''),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (clientUuid != null) 'client_uuid': clientUuid,
      'domba_id': dombaId,
      'tanggal_catat': tanggalCatat,
      if (berat != null) 'berat': berat,
      if (bcsScore != null) 'bcs_score': bcsScore,
      if (catatanKesehatan != null) 'catatan_kesehatan': catatanKesehatan,
      if (dicatatOleh != null) 'dicatat_oleh': dicatatOleh,
      if (createdAt != null) 'created_at': createdAt,
    };
  }
}
