import 'json_map.dart';

export '../../dashboard/data/models/dashboard_models.dart';
export '../../group/data/models/group_models.dart';
export 'json_map.dart';

int _intValue(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text) ?? 0,
      _ => 0,
    };

DateTime? _dateValue(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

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

class StudentTask {
  const StudentTask({
    required this.taskId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.assignedToName,
    required this.jiraIssueKey,
    this.requirementId,
    this.assignedTo,
    this.dueDate,
    this.completedAt,
  });

  factory StudentTask.fromJson(JsonMap json) => StudentTask(
        taskId: _intValue(json['taskId']),
        requirementId: json['requirementId'] == null
            ? null
            : _intValue(json['requirementId']),
        assignedTo:
            json['assignedTo'] == null ? null : _intValue(json['assignedTo']),
        title: json['title']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        status: json['status']?.toString() ?? 'TODO',
        priority: json['priority']?.toString() ?? 'MEDIUM',
        assignedToName: json['assignedToName']?.toString() ?? '',
        jiraIssueKey: json['jiraIssueKey']?.toString() ?? '',
        dueDate: _dateValue(json['dueDate']),
        completedAt: _dateValue(json['completedAt']),
      );

  final int taskId;
  final int? requirementId;
  final int? assignedTo;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String assignedToName;
  final String jiraIssueKey;
  final DateTime? dueDate;
  final DateTime? completedAt;
}
