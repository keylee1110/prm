import '../../../data/models/json_map.dart';

int _intValue(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text) ?? 0,
      _ => 0,
    };

class StudentProfile {
  const StudentProfile({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    required this.studentCode,
    required this.githubUsername,
    required this.jiraAccountId,
    required this.phone,
  });

  factory StudentProfile.fromJson(JsonMap json) => StudentProfile(
        userId: _intValue(json['userId']),
        email: json['email']?.toString() ?? '',
        fullName: json['fullName']?.toString() ?? '',
        role: json['role']?.toString() ?? '',
        studentCode: json['studentCode']?.toString() ?? '',
        githubUsername: json['githubUsername']?.toString() ?? '',
        jiraAccountId: json['jiraAccountId']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
      );

  final int userId;
  final String email;
  final String fullName;
  final String role;
  final String studentCode;
  final String githubUsername;
  final String jiraAccountId;
  final String phone;
}
