import '../../../data/models/json_map.dart';

int _intValue(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text) ?? 0,
      _ => 0,
    };

DateTime? _dateValue(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

class StudentGroup {
  const StudentGroup({
    required this.groupId,
    required this.groupCode,
    required this.groupName,
    required this.isLeader,
    required this.lecturerName,
    required this.projectName,
    required this.members,
    this.projectId,
    this.joinedAt,
  });

  factory StudentGroup.fromJson(JsonMap json) => StudentGroup(
        groupId: _intValue(json['groupId']),
        groupCode: json['groupCode']?.toString() ?? '',
        groupName: json['groupName']?.toString() ?? '',
        isLeader: json['isLeader'] == true,
        lecturerName: json['lecturerName']?.toString() ?? '',
        projectId:
            json['projectId'] == null ? null : _intValue(json['projectId']),
        projectName: json['projectName']?.toString() ?? '',
        joinedAt: _dateValue(json['joinedAt']),
        members: (json['members'] as List<dynamic>? ?? const [])
            .whereType<JsonMap>()
            .map(GroupMember.fromJson)
            .toList(growable: false),
      );

  final int groupId;
  final String groupCode;
  final String groupName;
  final bool isLeader;
  final String lecturerName;
  final int? projectId;
  final String projectName;
  final DateTime? joinedAt;
  final List<GroupMember> members;
}

class GroupMember {
  const GroupMember({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.isLeader,
    this.joinedAt,
  });

  factory GroupMember.fromJson(JsonMap json) => GroupMember(
        userId: _intValue(json['userId']),
        fullName: json['fullName']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        isLeader: json['isLeader'] == true,
        joinedAt: _dateValue(json['joinedAt']),
      );

  final int userId;
  final String fullName;
  final String email;
  final bool isLeader;
  final DateTime? joinedAt;
}
