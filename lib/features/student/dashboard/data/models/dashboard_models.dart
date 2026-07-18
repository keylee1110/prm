import '../../../data/models/json_map.dart';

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

DateTime? _dateValue(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

class StudentDashboard {
  const StudentDashboard({
    required this.overview,
    required this.tasksByStatus,
    required this.taskStats,
    required this.commitStats,
  });

  final PersonalOverview overview;
  final TaskStatusStats tasksByStatus;
  final PersonalTaskStats taskStats;
  final CommitStats commitStats;
}

class PersonalOverview {
  const PersonalOverview({
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.overdueTasks,
    required this.completionRate,
    required this.totalCommits,
    this.lastCommitDate,
  });

  factory PersonalOverview.fromJson(JsonMap json) => PersonalOverview(
        totalTasks: _intValue(json['totalTasks']),
        completedTasks: _intValue(json['completedTasks']),
        inProgressTasks: _intValue(json['inProgressTasks']),
        overdueTasks: _intValue(json['overdueTasks']),
        completionRate: _doubleValue(json['completionRate']),
        totalCommits: _intValue(json['totalCommits']),
        lastCommitDate: _dateValue(json['lastCommitDate']),
      );

  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int overdueTasks;
  final double completionRate;
  final int totalCommits;
  final DateTime? lastCommitDate;
}

class TaskStatusStats {
  const TaskStatusStats({
    required this.todoTasks,
    required this.inProgressTasks,
    required this.doneTasks,
    required this.totalTasks,
  });

  factory TaskStatusStats.fromJson(JsonMap json) => TaskStatusStats(
        todoTasks: _intValue(json['todoTasks']),
        inProgressTasks: _intValue(json['inProgressTasks']),
        doneTasks: _intValue(json['doneTasks']),
        totalTasks: _intValue(json['totalTasks']),
      );

  final int todoTasks;
  final int inProgressTasks;
  final int doneTasks;
  final int totalTasks;

  int percentage(int value) =>
      totalTasks == 0 ? 0 : ((value / totalTasks) * 100).round();
}

class PersonalTaskStats {
  const PersonalTaskStats({
    required this.tasksAssigned,
    required this.tasksCompleted,
    required this.tasksPending,
    required this.completionPercentage,
  });

  factory PersonalTaskStats.fromJson(JsonMap json) => PersonalTaskStats(
        tasksAssigned: _intValue(json['tasksAssigned']),
        tasksCompleted: _intValue(json['tasksCompleted']),
        tasksPending: _intValue(json['tasksPending']),
        completionPercentage: _doubleValue(json['completionPercentage']),
      );

  final int tasksAssigned;
  final int tasksCompleted;
  final int tasksPending;
  final double completionPercentage;
}

class CommitStats {
  const CommitStats({
    required this.totalCommits,
    required this.commitsThisWeek,
    required this.commitsThisMonth,
    required this.averageCommitsPerDay,
    this.lastCommitDate,
    this.updatedAt,
  });

  factory CommitStats.fromJson(JsonMap json) => CommitStats(
        totalCommits: _intValue(json['totalCommits']),
        commitsThisWeek: _intValue(json['commitsThisWeek']),
        commitsThisMonth: _intValue(json['commitsThisMonth']),
        averageCommitsPerDay: _doubleValue(json['averageCommitsPerDay']),
        lastCommitDate: _dateValue(json['lastCommitDate']),
        updatedAt: _dateValue(json['updatedAt']),
      );

  final int totalCommits;
  final int commitsThisWeek;
  final int commitsThisMonth;
  final double averageCommitsPerDay;
  final DateTime? lastCommitDate;
  final DateTime? updatedAt;
}
