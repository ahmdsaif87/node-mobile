class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String? noHp;
  final String role;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.noHp,
    this.role = 'customer',
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? 0,
      fullName: map['full_name'] ?? '',
      email: map['email'] ?? '',
      noHp: map['no_hp'],
      role: map['role'] ?? 'customer',
    );
  }
}
