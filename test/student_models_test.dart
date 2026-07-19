import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/auth/data/models/user_model.dart';
import 'package:jgms_mobile/features/student/dashboard/data/models/dashboard_models.dart';
import 'package:jgms_mobile/features/student/group/data/models/group_models.dart';
import 'package:jgms_mobile/features/student/profile/data/models/student_profile.dart';
import 'package:jgms_mobile/features/student/task/data/models/student_task.dart';

void main() {
  group('Student models', () {
    test('parses dashboard values with tolerant numeric types', () {
      final status = TaskStatusStats.fromJson({
        'todoTasks': '2',
        'inProgressTasks': 3.0,
        'doneTasks': 5,
        'totalTasks': 10,
      });
      final commits = CommitStats.fromJson({
        'totalCommits': 12,
        'commitsThisWeek': 3,
        'commitsThisMonth': 8,
        'averageCommitsPerDay': 1.5,
        'lastCommitDate': '2026-07-14T08:00:00Z',
      });

      expect(status.todoTasks, 2);
      expect(status.percentage(status.doneTasks), 50);
      expect(commits.averageCommitsPerDay, 1.5);
      expect(commits.lastCommitDate, isNotNull);
    });

    test('parses group members and nullable project data', () {
      final group = StudentGroup.fromJson({
        'groupId': 7,
        'groupCode': 'SE-01',
        'groupName': 'JGMS',
        'isLeader': true,
        'members': [
          {
            'userId': 3,
            'fullName': 'Nguyen Van A',
            'email': 'a@example.com',
            'isLeader': true,
          },
        ],
      });

      expect(group.groupCode, 'SE-01');
      expect(group.projectId, isNull);
      expect(group.members.single.isLeader, isTrue);
    });

    test('parses profile identifiers and nullable account values', () {
      final profile = StudentProfile.fromJson({
        'userId': '42',
        'email': 'student@example.com',
        'fullName': 'Student',
        'role': 'STUDENT',
        'studentCode': 'SE123456',
        'githubUsername': null,
        'jiraAccountId': 'jira-user',
        'phone': '0901234567',
      });

      expect(profile.userId, 42);
      expect(profile.githubUsername, isEmpty);
      expect(profile.jiraAccountId, 'jira-user');
    });

    test('parses task defaults, identifiers, and dates', () {
      final task = StudentTask.fromJson({
        'taskId': '9',
        'requirementId': 3.0,
        'title': 'Implement login',
        'dueDate': '2026-07-20T08:00:00Z',
      });

      expect(task.taskId, 9);
      expect(task.requirementId, 3);
      expect(task.status, 'TODO');
      expect(task.priority, 'MEDIUM');
      expect(task.dueDate, isNotNull);
    });
  });

  test('UserModel accepts numeric userId from backend', () {
    final user = UserModel.fromJson({
      'userId': 42,
      'email': 'student@example.com',
      'fullName': 'Student',
      'role': 'STUDENT',
    });

    expect(user.id, '42');
    expect(user.role, 'STUDENT');
  });
}
