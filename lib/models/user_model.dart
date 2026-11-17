class UserModel {
  final int id;
  final String nama;
  final String role;
  final String? email;
  final String status;
  final String? kandangTugas;
  final int jumlahEntri;
  final Map<String, int>? rincianEntri;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.nama,
    required this.role,
    this.email,
    this.status = 'aktif',
    this.kandangTugas,
    this.jumlahEntri = 0,
    this.rincianEntri,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    Map<String, int>? rincian;
    if (json['rincian_entri'] is Map) {
      final raw = json['rincian_entri'] as Map;
      rincian = {
        'performa': _parseInt(raw['performa']),
        'domba_dibuat': _parseInt(raw['domba_dibuat']),
        'perkawinan': _parseInt(raw['perkawinan']),
        'kelahiran_dilaporkan': _parseInt(raw['kelahiran_dilaporkan']),
      };
    }

    return UserModel(
      id: _parseInt(json['id']),
      nama: (json['nama'] ?? json['name'] ?? 'Tanpa Nama').toString(),
      role: (json['role'] ?? 'peternak').toString(),
      email: json['email']?.toString(),
      status: (json['status'] ??
              (json['is_active'] == false ? 'non_aktif' : 'aktif'))
          .toString(),
      kandangTugas: json['kandang_tugas']?.toString(),
      jumlahEntri: _parseInt(json['jumlah_entri']),
      rincianEntri: rincian,
      createdAt: json['created_at']?.toString(),
    );
  }

  static int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'role': role,
      'email': email,
      'status': status,
      if (kandangTugas != null) 'kandang_tugas': kandangTugas,
      'jumlah_entri': jumlahEntri,
      if (rincianEntri != null) 'rincian_entri': rincianEntri,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  UserModel copyWith({
    int? id,
    String? nama,
    String? role,
    String? email,
    String? status,
    String? kandangTugas,
    int? jumlahEntri,
    Map<String, int>? rincianEntri,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      role: role ?? this.role,
      email: email ?? this.email,
      status: status ?? this.status,
      kandangTugas: kandangTugas ?? this.kandangTugas,
      jumlahEntri: jumlahEntri ?? this.jumlahEntri,
      rincianEntri: rincianEntri ?? this.rincianEntri,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
