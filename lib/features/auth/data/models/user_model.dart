class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? role;

  String get normalizedRole => role?.trim().toUpperCase() ?? '';

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? json['userId'] ?? json['sub'] ?? '').toString(),
      email: json['email']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? json['name']?.toString() ?? '',
      role: json['role']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'role': role,
    };
  }
}
