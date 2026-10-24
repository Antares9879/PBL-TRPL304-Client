class DombaModel {
  final int id;
  final String? tagId;
  final String? nama;
  final String jenisKelamin;
  final String? tanggalLahir;
  final String? ras;
  final String? kandang;
  final String status;
  final String? sumberEntri;
  final String statusVerifikasi;
  final bool isFoundationStock;
  final int? sireId;
  final int? damId;
  final String? createdAt;

  DombaModel({
    required this.id,
    this.tagId,
    this.nama,
    required this.jenisKelamin,
    this.tanggalLahir,
    this.ras,
    this.kandang,
    required this.status,
    this.sumberEntri,
    required this.statusVerifikasi,
    required this.isFoundationStock,
    this.sireId,
    this.damId,
    this.createdAt,
  });

  factory DombaModel.fromJson(Map<String, dynamic> json) {
    return DombaModel(
      id: json['id'] ?? 0,
      tagId: json['tag_id'],
      nama: json['nama'] ?? json['tag_id'] ?? 'Domba #${json['id']}',
      jenisKelamin: json['jenis_kelamin'] ?? 'jantan',
      tanggalLahir: json['tanggal_lahir'],
      ras: json['ras'] ?? 'Lokal',
      kandang: json['kandang'],
      status: json['status'] ?? 'aktif',
      sumberEntri: json['sumber_entri'],
      statusVerifikasi: json['status_verifikasi'] ?? 'pending',
      isFoundationStock: json['is_foundation_stock'] ?? false,
      sireId: json['sire_id'],
      damId: json['dam_id'],
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tag_id': tagId,
      'nama': nama,
      'jenis_kelamin': jenisKelamin,
      'tanggal_lahir': tanggalLahir,
      'ras': ras,
      'kandang': kandang,
      'status': status,
      'sumber_entri': sumberEntri,
      'status_verifikasi': statusVerifikasi,
      'is_foundation_stock': isFoundationStock,
      'sire_id': sireId,
      'dam_id': damId,
      'created_at': createdAt,
    };
  }
}
