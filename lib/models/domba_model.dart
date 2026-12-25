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

bool canEditDombaParents(DombaModel domba) =>
    domba.sumberEntri != 'kelahiran_tercatat';

Map<String, dynamic> buildDombaUpdatePayload({
  required DombaModel original,
  required String tagId,
  required String nama,
  required String jenisKelamin,
  required String status,
  required bool isFoundationStock,
  required String? tanggalLahir,
  required String? ras,
  required String? kandang,
  required int? sireId,
  required int? damId,
}) {
  final payload = <String, dynamic>{};

  if (tagId != (original.tagId ?? '').trim()) payload['tag_id'] = tagId;
  if (nama != (original.nama ?? '').trim()) {
    payload['nama'] = nama.isEmpty ? null : nama;
  }
  if (jenisKelamin != original.jenisKelamin.toLowerCase()) {
    payload['jenis_kelamin'] = jenisKelamin;
  }
  if (status != original.status) payload['status'] = status;
  if (tanggalLahir != null && tanggalLahir != original.tanggalLahir) {
    payload['tanggal_lahir'] = tanggalLahir;
  }
  if (ras != null && ras != original.ras) payload['ras'] = ras;
  if (kandang != (original.kandang ?? '').trim()) {
    payload['kandang'] = kandang?.isEmpty == true ? null : kandang;
  }

  if (!canEditDombaParents(original)) return payload;

  var normalizedFoundation = isFoundationStock;
  var normalizedSireId = sireId;
  var normalizedDamId = damId;

  if (normalizedSireId != null || normalizedDamId != null) {
    normalizedFoundation = false;
  }
  if (normalizedFoundation) {
    normalizedSireId = null;
    normalizedDamId = null;
  }

  if (normalizedFoundation != original.isFoundationStock) {
    payload['is_foundation_stock'] = normalizedFoundation;
  }
  if (normalizedSireId != original.sireId) {
    payload['sire_id'] = normalizedSireId;
  }
  if (normalizedDamId != original.damId) {
    payload['dam_id'] = normalizedDamId;
  }

  return payload;
}

DombaModel mergeDombaUpdatePayload(
  DombaModel original,
  Map<String, dynamic> payload,
) {
  final merged = <String, dynamic>{...original.toJson(), ...payload};
  return DombaModel.fromJson(merged);
}

List<DombaModel> filterDombasByBirthDateRange(
  List<DombaModel> dombas,
  DateTime? start,
  DateTime? end,
) {
  if (start == null && end == null) return List<DombaModel>.from(dombas);

  return dombas.where((domba) {
    final rawDate = domba.tanggalLahir;
    if (rawDate == null || rawDate.isEmpty) return false;
    final date = DateTime.tryParse(rawDate);
    if (date == null) return false;

    final birthDate = DateTime(date.year, date.month, date.day);
    final startDate = start == null
        ? null
        : DateTime(start.year, start.month, start.day);
    final endDate = end == null ? null : DateTime(end.year, end.month, end.day);
    if (startDate != null && birthDate.isBefore(startDate)) return false;
    if (endDate != null && birthDate.isAfter(endDate)) return false;
    return true;
  }).toList();
}

List<DombaModel> sortDombas(
  List<DombaModel> dombas,
  String field,
  String direction,
) {
  final ascending = direction == 'asc';
  final sorted = List<DombaModel>.from(dombas);

  sorted.sort((a, b) {
    int comparison;
    if (field == 'tanggal_lahir') {
      final aDate = DateTime.tryParse(a.tanggalLahir ?? '');
      final bDate = DateTime.tryParse(b.tanggalLahir ?? '');
      if (aDate == null && bDate == null) {
        comparison = 0;
      } else if (aDate == null) {
        return 1;
      } else if (bDate == null) {
        return -1;
      } else {
        comparison = aDate.compareTo(bDate);
      }
    } else if (field == 'created_at') {
      final aDate = DateTime.tryParse(a.createdAt ?? '');
      final bDate = DateTime.tryParse(b.createdAt ?? '');
      if (aDate == null && bDate == null) {
        comparison = 0;
      } else if (aDate == null) {
        return 1;
      } else if (bDate == null) {
        return -1;
      } else {
        comparison = aDate.compareTo(bDate);
      }
    } else {
      comparison = a.id.compareTo(b.id);
    }
    return ascending ? comparison : -comparison;
  });
  return sorted;
}

Map<String, dynamic> buildDombaCreatePayload({
  required bool isAdmin,
  required String tagId,
  required String nama,
  required String jenisKelamin,
  required String tanggalLahir,
  required String? ras,
  required String? kandang,
  int? sireId,
  int? damId,
  bool isFoundationStock = false,
  String? sireGender,
  String? damGender,
}) {
  final payload = <String, dynamic>{
    'tag_id': tagId,
    if (nama.isNotEmpty) 'nama': nama,
    'jenis_kelamin': jenisKelamin,
    'tanggal_lahir': tanggalLahir,
  };
  if (ras != null) payload['ras'] = ras;
  if (kandang?.isNotEmpty == true) payload['kandang'] = kandang;

  if (!isAdmin) return payload;

  if (isFoundationStock) {
    payload['is_foundation_stock'] = true;
    return payload;
  }

  if (sireId != null &&
      sireGender != null &&
      sireGender.toLowerCase() != 'jantan') {
    throw ArgumentError('Sire harus berjenis kelamin jantan');
  }
  if (damId != null &&
      damGender != null &&
      damGender.toLowerCase() != 'betina') {
    throw ArgumentError('Dam harus berjenis kelamin betina');
  }

  payload['is_foundation_stock'] = false;
  if (sireId != null) payload['sire_id'] = sireId;
  if (damId != null) payload['dam_id'] = damId;
  return payload;
}
