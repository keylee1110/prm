typedef JsonMap = Map<String, dynamic>;

int _intValue(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text) ?? 0,
      _ => 0,
    };

double _doubleValue(dynamic value) => switch (value) {
      num number => number.toDouble(),
      String text => double.tryParse(text) ?? 0,
      _ => 0,
    };

String _text(dynamic value) => value?.toString() ?? '';

DateTime? _dateValue(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

class LecturerProfile {
  const LecturerProfile({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.role,
    required this.phone,
    required this.status,
  });

  factory LecturerProfile.fromJson(JsonMap json) => LecturerProfile(
        userId: _intValue(json['userId']),
        email: _text(json['email']),
        fullName: _text(json['fullName']),
        role: _text(json['role']),
        phone: _text(json['phone']),
        status: _text(json['status']),
      );

  final int userId;
  final String email;
  final String fullName;
  final String role;
  final String phone;
  final String status;
}

class LecturerGroup {
  const LecturerGroup({
    required this.groupId,
    required this.groupCode,
    required this.groupName,
    required this.lecturerName,
    required this.leaderName,
    required this.projectName,
    required this.status,
    required this.memberCount,
    required this.members,
    this.lecturerId,
    this.leaderId,
    this.projectId,
  });

  factory LecturerGroup.fromJson(JsonMap json) {
    final members = (json['members'] as List<dynamic>? ?? const [])
        .whereType<JsonMap>()
        .map(LecturerMember.fromJson)
        .toList(growable: false);
    return LecturerGroup(
      groupId: _intValue(json['groupId']),
      groupCode: _text(json['groupCode']),
      groupName: _text(json['groupName']),
      lecturerId:
          json['lecturerId'] == null ? null : _intValue(json['lecturerId']),
      lecturerName: _text(json['lecturerName']),
      leaderId: json['leaderId'] == null ? null : _intValue(json['leaderId']),
      leaderName: _text(json['leaderName']),
      projectId:
          json['projectId'] == null ? null : _intValue(json['projectId']),
      projectName: _text(json['projectName']),
      status: _text(json['status']),
      memberCount: json['memberCount'] == null
          ? members.length
          : _intValue(json['memberCount']),
      members: members,
    );
  }

  final int groupId;
  final String groupCode;
  final String groupName;
  final int? lecturerId;
  final String lecturerName;
  final int? leaderId;
  final String leaderName;
  final int? projectId;
  final String projectName;
  final String status;
  final int memberCount;
  final List<LecturerMember> members;
}

class LecturerMember {
  const LecturerMember({
    required this.memberId,
    required this.userId,
    required this.userName,
    required this.email,
    required this.isLeader,
    this.joinedAt,
  });

  factory LecturerMember.fromJson(JsonMap json) => LecturerMember(
        memberId: _intValue(json['memberId']),
        userId: _intValue(json['userId']),
        userName: _text(json['userName']),
        email: _text(json['email']),
        isLeader: json['isLeader'] == true,
        joinedAt: _dateValue(json['joinedAt']),
      );

  final int memberId;
  final int userId;
  final String userName;
  final String email;
  final bool isLeader;
  final DateTime? joinedAt;
}

class LecturerTask {
  const LecturerTask({
    required this.taskId,
    required this.title,
    required this.status,
    required this.priority,
    required this.assignedToName,
    this.dueDate,
  });

  factory LecturerTask.fromJson(JsonMap json) => LecturerTask(
        taskId: _intValue(json['taskId']),
        title: _text(json['title']),
        status: _text(json['status']),
        priority: _text(json['priority']),
        assignedToName: _text(json['assignedToName']),
        dueDate: _dateValue(json['dueDate']),
      );

  final int taskId;
  final String title;
  final String status;
  final String priority;
  final String assignedToName;
  final DateTime? dueDate;
}

class LecturerRequirement {
  const LecturerRequirement({
    required this.requirementId,
    required this.requirementCode,
    required this.title,
    required this.jiraStatus,
    required this.priority,
  });

  factory LecturerRequirement.fromJson(JsonMap json) => LecturerRequirement(
        requirementId: _intValue(json['requirementId']),
        requirementCode: _text(json['requirementCode']),
        title: _text(json['title']),
        jiraStatus: _text(json['jiraStatus']),
        priority: _text(json['priority']),
      );

  final int requirementId;
  final String requirementCode;
  final String title;
  final String jiraStatus;
  final String priority;
}

class LecturerProgressReport {
  const LecturerProgressReport({
    required this.reportId,
    required this.reportType,
    required this.generatedByName,
    this.generatedAt,
    this.createdAt,
  });

  factory LecturerProgressReport.fromJson(JsonMap json) =>
      LecturerProgressReport(
        reportId: _intValue(json['reportId']),
        reportType: _text(json['reportType']),
        generatedByName: _text(json['generatedByName']),
        generatedAt: _dateValue(json['generatedAt']),
        createdAt: _dateValue(json['createdAt']),
      );

  final int reportId;
  final String reportType;
  final String generatedByName;
  final DateTime? generatedAt;
  final DateTime? createdAt;

  DateTime? get displayDate => createdAt ?? generatedAt;
}

class LecturerCommitStatistics {
  const LecturerCommitStatistics({
    required this.groupCode,
    required this.totalCommits,
    required this.totalAdditions,
    required this.totalDeletions,
    required this.totalChangedFiles,
    required this.members,
  });

  factory LecturerCommitStatistics.fromJson(JsonMap json) =>
      LecturerCommitStatistics(
        groupCode: _text(json['groupCode']),
        totalCommits: _intValue(json['totalCommits']),
        totalAdditions: _intValue(json['totalAdditions']),
        totalDeletions: _intValue(json['totalDeletions']),
        totalChangedFiles: _intValue(json['totalChangedFiles']),
        members: (json['members'] as List<dynamic>? ?? const [])
            .whereType<JsonMap>()
            .map(LecturerMemberCommitStatistics.fromJson)
            .toList(growable: false),
      );

  final String groupCode;
  final int totalCommits;
  final int totalAdditions;
  final int totalDeletions;
  final int totalChangedFiles;
  final List<LecturerMemberCommitStatistics> members;
}

class LecturerMemberCommitStatistics {
  const LecturerMemberCommitStatistics({
    required this.userId,
    required this.userName,
    required this.totalCommits,
    required this.totalAdditions,
    required this.totalDeletions,
    required this.totalChangedFiles,
    required this.commitFrequency,
    this.avgCommitSize,
    this.lastCommitDate,
  });

  factory LecturerMemberCommitStatistics.fromJson(JsonMap json) =>
      LecturerMemberCommitStatistics(
        userId: _intValue(json['userId']),
        userName: _text(json['userName']),
        totalCommits: _intValue(json['totalCommits']),
        totalAdditions: _intValue(json['totalAdditions']),
        totalDeletions: _intValue(json['totalDeletions']),
        totalChangedFiles: _intValue(json['totalChangedFiles']),
        commitFrequency: _doubleValue(json['commitFrequency']),
        avgCommitSize: json['avgCommitSize'] == null
            ? null
            : _intValue(json['avgCommitSize']),
        lastCommitDate: _dateValue(json['lastCommitDate']),
      );

  final int userId;
  final String userName;
  final int totalCommits;
  final int totalAdditions;
  final int totalDeletions;
  final int totalChangedFiles;
  final double commitFrequency;
  final int? avgCommitSize;
  final DateTime? lastCommitDate;
}

class LecturerGroupContext {
  const LecturerGroupContext({
    required this.group,
    required this.members,
    required this.tasks,
    required this.requirements,
  });

  final LecturerGroup group;
  final List<LecturerMember> members;
  final List<LecturerTask> tasks;
  final List<LecturerRequirement> requirements;
}
