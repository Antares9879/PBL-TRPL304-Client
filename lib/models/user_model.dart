class UserModel {
  final int id;
  final String nama;
  final String role;
  final String? email;

  UserModel({
    required this.id,
    required this.nama,
    required this.role,
    this.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      nama: json['nama'],
      role: json['role'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'role': role,
      'email': email,
    };
  }
}
