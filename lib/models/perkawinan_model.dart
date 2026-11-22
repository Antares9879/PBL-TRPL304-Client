class PerkawinanModel {
  final int id;
  final int sireId;
  final int damId;
  final String tanggalKawin;
  final String? blokKandang;
  final String? tanggalKelahiran;
  final String? kondisiInduk;
  final int? dilaporkanOleh;
  final String? createdAt;
  final String? updatedAt;
  final String? sireTagId;
  final String? sireNama;
  final String? sireRas;
  final String? damTagId;
  final String? damNama;
  final String? damRas;

  PerkawinanModel({
    required this.id,
    required this.sireId,
    required this.damId,
    required this.tanggalKawin,
    this.blokKandang,
    this.tanggalKelahiran,
    this.kondisiInduk,
    this.dilaporkanOleh,
    this.createdAt,
    this.updatedAt,
    this.sireTagId,
    this.sireNama,
    this.sireRas,
    this.damTagId,
    this.damNama,
    this.damRas,
  });

  bool get sudahMelahirkan =>
      tanggalKelahiran != null && tanggalKelahiran!.trim().isNotEmpty;

  factory PerkawinanModel.fromJson(Map<String, dynamic> json) {
    final sireMap = json['sire'] is Map ? json['sire'] as Map : null;
    final damMap = json['dam'] is Map ? json['dam'] as Map : null;

    return PerkawinanModel(
      id: _parseInt(json['id']),
      sireId: _parseInt(json['sire_id'] ?? json['pejantan_id']),
      damId: _parseInt(json['dam_id'] ?? json['induk_id']),
      tanggalKawin: (json['tanggal_kawin'] ?? '').toString(),
      blokKandang: json['blok_kandang']?.toString(),
      tanggalKelahiran: json['tanggal_kelahiran']?.toString(),
      kondisiInduk: json['kondisi_induk']?.toString(),
      dilaporkanOleh: json['dilaporkan_oleh'] != null
          ? _parseInt(json['dilaporkan_oleh'])
          : null,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      sireTagId: sireMap?['tag_id']?.toString(),
      sireNama: sireMap?['nama']?.toString(),
      sireRas: sireMap?['ras']?.toString(),
      damTagId: damMap?['tag_id']?.toString(),
      damNama: damMap?['nama']?.toString(),
      damRas: damMap?['ras']?.toString(),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sire_id': sireId,
      'dam_id': damId,
      'tanggal_kawin': tanggalKawin,
      if (blokKandang != null) 'blok_kandang': blokKandang,
      if (tanggalKelahiran != null) 'tanggal_kelahiran': tanggalKelahiran,
      if (kondisiInduk != null) 'kondisi_induk': kondisiInduk,
      if (dilaporkanOleh != null) 'dilaporkan_oleh': dilaporkanOleh,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }
}
