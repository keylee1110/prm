import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dashboard/presentation/providers/dashboard_provider.dart'
    as dashboard;
import '../../task/data/repository/task_repository.dart';
import '../../task/presentation/providers/task_provider.dart' as task;
import '../../requirement/data/repository/requirement_repository.dart';
import '../../requirement/presentation/providers/requirement_provider.dart'
    as requirement;
import '../../data/models/student_models.dart';
import '../../data/student_repository.dart';

final myGroupProvider = FutureProvider<StudentGroup?>((ref) {
  return ref.read(studentRepositoryProvider).getMyGroup();
});

final studentProfileProvider = FutureProvider<StudentProfile>((ref) {
  return ref.read(studentRepositoryProvider).getProfile();
});

final groupIssuesProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref.read(studentRepositoryProvider).getGroupIssues(groupCode);
});

final issueSyncStatusProvider =
    FutureProvider.family<JsonMap, String>((ref, groupCode) {
  return ref.read(studentRepositoryProvider).getIssueSyncStatus(groupCode);
});

class CommitStatisticsQuery {
  const CommitStatisticsQuery(this.groupCode, {this.startDate, this.endDate});

  final String groupCode;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  bool operator ==(Object other) =>
      other is CommitStatisticsQuery &&
      other.groupCode == groupCode &&
      other.startDate == startDate &&
      other.endDate == endDate;

  @override
  int get hashCode => Object.hash(groupCode, startDate, endDate);
}

final groupCommitStatisticsProvider =
    FutureProvider.family<JsonMap, CommitStatisticsQuery>((ref, query) {
  return ref.read(studentRepositoryProvider).getGroupCommitStatistics(
        query.groupCode,
        startDate: query.startDate,
        endDate: query.endDate,
      );
});

final srsDocumentsProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref.read(studentRepositoryProvider).getSrsDocuments(groupCode);
});

final progressReportsProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref.read(studentRepositoryProvider).getProgressReports(groupCode);
});

final studentActionsProvider =
    StateNotifierProvider<StudentActions, AsyncValue<void>>((ref) {
  return StudentActions(ref);
});

class StudentActions extends StateNotifier<AsyncValue<void>> {
  StudentActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;
  StudentRepository get _repository => _ref.read(studentRepositoryProvider);
  TaskRepository get _taskRepository => _ref.read(taskRepositoryProvider);
  RequirementRepository get _requirementRepository =>
      _ref.read(requirementRepositoryProvider);

  Future<bool> updateProfile({
    required String phone,
    required String githubUsername,
    required String jiraAccountId,
  }) =>
      _run(
        () => _repository.updateProfile(
          phone: phone,
          githubUsername: githubUsername,
          jiraAccountId: jiraAccountId,
        ),
        invalidate: () => _ref.invalidate(studentProfileProvider),
      );

  Future<bool> updateTaskStatus(int taskId, String status) => _run(
        () => _taskRepository.updateTaskStatus(taskId, status),
        invalidate: _invalidateTasks,
      );

  Future<bool> completeTask(int taskId) => _run(
        () => _taskRepository.completeTask(taskId),
        invalidate: _invalidateTasks,
      );

  Future<bool> syncIssues(String groupCode) => _run(
        () => _repository.syncGroupIssues(groupCode),
        invalidate: () {
          _ref.invalidate(groupIssuesProvider(groupCode));
          _ref.invalidate(issueSyncStatusProvider(groupCode));
        },
      );

  Future<bool> saveRequirement(
    String groupCode,
    JsonMap data, {
    int? requirementId,
  }) =>
      _run(
        () => requirementId == null
            ? _requirementRepository.createRequirement(groupCode, data)
            : _requirementRepository.updateRequirement(
                groupCode, requirementId, data),
        invalidate: () =>
            _ref.invalidate(requirement.groupRequirementsProvider(groupCode)),
      );

  Future<bool> deleteRequirement(String groupCode, int requirementId) => _run(
        () =>
            _requirementRepository.deleteRequirement(groupCode, requirementId),
        invalidate: () =>
            _ref.invalidate(requirement.groupRequirementsProvider(groupCode)),
      );

  Future<bool> importRequirements(String groupCode) => _run(
        () => _requirementRepository.importRequirements(groupCode),
        invalidate: () =>
            _ref.invalidate(requirement.groupRequirementsProvider(groupCode)),
      );

  Future<bool> saveGroupTask(
    String groupCode,
    JsonMap data, {
    int? taskId,
  }) =>
      _run(
        () => taskId == null
            ? _taskRepository.createGroupTask(groupCode, data)
            : _taskRepository.updateGroupTask(groupCode, taskId, data),
        invalidate: () => _ref.invalidate(task.groupTasksProvider(groupCode)),
      );

  Future<bool> createGroupTaskFromJira(String groupCode, JsonMap data) => _run(
        () => _taskRepository.createGroupTaskFromJira(groupCode, data),
        invalidate: () => _ref.invalidate(task.groupTasksProvider(groupCode)),
      );

  Future<bool> deleteGroupTask(String groupCode, int taskId) => _run(
        () => _taskRepository.deleteGroupTask(groupCode, taskId),
        invalidate: () => _ref.invalidate(task.groupTasksProvider(groupCode)),
      );

  Future<bool> generateSrs(String groupCode, JsonMap data) => _run(
        () => _repository.generateSrsDocument(groupCode, data),
        invalidate: () => _ref.invalidate(srsDocumentsProvider(groupCode)),
      );

  Future<bool> updateSrs(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _run(
        () => _repository.updateSrsDocument(groupCode, documentId, data),
        invalidate: () => _ref.invalidate(srsDocumentsProvider(groupCode)),
      );

  Future<bool> regenerateSrs(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _run(
        () => _repository.regenerateSrsDocument(groupCode, documentId, data),
        invalidate: () => _ref.invalidate(srsDocumentsProvider(groupCode)),
      );

  Future<JsonMap?> generateSrsWithAi(String groupCode, JsonMap data) async {
    state = const AsyncLoading();
    try {
      final result = await _repository.generateSrsDocumentAi(groupCode, data);
      _ref.invalidate(srsDocumentsProvider(groupCode));
      state = const AsyncData(null);
      return result;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<bool> createProgressReport(String groupCode, JsonMap data) => _run(
        () => _repository.createProgressReport(groupCode, data),
        invalidate: () => _ref.invalidate(progressReportsProvider(groupCode)),
      );

  Future<bool> _run(
    Future<dynamic> Function() operation, {
    required void Function() invalidate,
  }) async {
    state = const AsyncLoading();
    try {
      await operation();
      invalidate();
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  void _invalidateTasks() {
    _ref.invalidate(task.myTasksProvider);
    _ref.invalidate(dashboard.studentDashboardProvider);
  }
}
