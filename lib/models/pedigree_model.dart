class PedigreeNode {
  final int id;
  final String? tagId;
  final String? nama;
  final String jenisKelamin;
  final String? tanggalLahir;
  final String? ras;
  final String status;
  final String statusVerifikasi;
  final String kelengkapanData;
  final bool terpotong;
  
  // Untuk arah leluhur
  final PedigreeNode? sire;
  final PedigreeNode? dam;
  
  // Untuk arah keturunan
  final List<PedigreeNode>? anak;

  PedigreeNode({
    required this.id,
    this.tagId,
    this.nama,
    required this.jenisKelamin,
    this.tanggalLahir,
    this.ras,
    required this.status,
    required this.statusVerifikasi,
    required this.kelengkapanData,
    required this.terpotong,
    this.sire,
    this.dam,
    this.anak,
  });

  factory PedigreeNode.fromJson(Map<String, dynamic> json) {
    return PedigreeNode(
      id: json['id'] ?? 0,
      tagId: json['tag_id'],
      nama: json['nama'],
      jenisKelamin: json['jenis_kelamin'] ?? 'jantan',
      tanggalLahir: json['tanggal_lahir'],
      ras: json['ras'],
      status: json['status'] ?? 'aktif',
      statusVerifikasi: json['status_verifikasi'] ?? 'pending',
      kelengkapanData: json['kelengkapan_data'] ?? 'tidak_diketahui',
      terpotong: json['terpotong'] ?? false,
      sire: json['sire'] != null ? PedigreeNode.fromJson(json['sire']) : null,
      dam: json['dam'] != null ? PedigreeNode.fromJson(json['dam']) : null,
      anak: json['anak'] != null 
        ? (json['anak'] as List).map((e) => PedigreeNode.fromJson(e)).toList()
        : null,
    );
  }

  String get displayName => nama ?? tagId ?? 'ID #$id';
  
  String get kelengkapanLabel {
    switch (kelengkapanData) {
      case 'lengkap':
        return 'Lengkap';
      case 'sebagian':
        return 'Sebagian';
      case 'foundation':
        return 'Foundation Stock';
      case 'tidak_diketahui':
      default:
        return 'Tidak Diketahui';
    }
  }
}

class PedigreeResponse {
  final PedigreeNode root;
  final String arah;
  final int kedalaman;
  final int jumlahSimpul;
  final int batasSimpul;
  final bool terpotong;

  PedigreeResponse({
    required this.root,
    required this.arah,
    required this.kedalaman,
    required this.jumlahSimpul,
    required this.batasSimpul,
    required this.terpotong,
  });

  factory PedigreeResponse.fromJson(Map<String, dynamic> json) {
    return PedigreeResponse(
      root: PedigreeNode.fromJson(json['data']),
      arah: json['meta']['arah'] ?? 'leluhur',
      kedalaman: json['meta']['kedalaman'] ?? 4,
      jumlahSimpul: json['meta']['jumlah_simpul'] ?? 0,
      batasSimpul: json['meta']['batas_simpul'] ?? 500,
      terpotong: json['meta']['terpotong'] ?? false,
    );
  }
}
