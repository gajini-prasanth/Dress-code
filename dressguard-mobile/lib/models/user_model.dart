class UserModel {
  final int id;
  final String username;
  final String email;
  final String fullName;
  final String role;
  final String? department;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
    required this.role,
    this.department,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      role: json['role'] ?? 'ROLE_STAFF',
      department: json['department'],
    );
  }
}

