class PerkawinanModel {
  final int id;
  final int sireId;
  final int damId;
  final String tanggalKawin;
  final String? blokKandang;

  PerkawinanModel({
    required this.id,
    required this.sireId,
    required this.damId,
    required this.tanggalKawin,
    this.blokKandang,
  });

  factory PerkawinanModel.fromJson(Map<String, dynamic> json) {
    return PerkawinanModel(
      id: json['id'],
      sireId: json['sire_id'],
      damId: json['dam_id'],
      tanggalKawin: json['tanggal_kawin'],
      blokKandang: json['blok_kandang'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sire_id': sireId,
      'dam_id': damId,
      'tanggal_kawin': tanggalKawin,
      'blok_kandang': blokKandang,
    };
  }
}
