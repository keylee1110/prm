import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/presentation/providers/dashboard_provider.dart'
    as dashboard;
import '../../../data/models/json_map.dart';
import '../../data/repository/task_repository.dart';
import 'task_provider.dart' as task;

final taskActionsProvider =
    StateNotifierProvider<TaskActions, AsyncValue<void>>((ref) {
  return TaskActions(ref);
});

class TaskActions extends StateNotifier<AsyncValue<void>> {
  TaskActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  TaskRepository get _repository => _ref.read(taskRepositoryProvider);

  Future<bool> updateTaskStatus(int taskId, String status) => _run(
        () => _repository.updateTaskStatus(taskId, status),
        invalidate: _invalidatePersonalTasks,
      );

  Future<bool> completeTask(int taskId) => _run(
        () => _repository.completeTask(taskId),
        invalidate: _invalidatePersonalTasks,
      );

  Future<bool> saveGroupTask(
    String groupCode,
    JsonMap data, {
    int? taskId,
  }) =>
      _run(
        () => taskId == null
            ? _repository.createGroupTask(groupCode, data)
            : _repository.updateGroupTask(groupCode, taskId, data),
        invalidate: () => _invalidateGroupTasks(groupCode),
      );

  Future<bool> createGroupTaskFromJira(String groupCode, JsonMap data) => _run(
        () => _repository.createGroupTaskFromJira(groupCode, data),
        invalidate: () => _invalidateGroupTasks(groupCode),
      );

  Future<bool> importAssignedTasksFromJira(String groupCode) => _run(
        () => _repository.importAssignedTasksFromJira(groupCode),
        invalidate: () => _invalidateGroupTasks(groupCode),
      );

  Future<bool> assignGroupTask(
    String groupCode,
    int taskId,
    int memberId,
  ) =>
      _run(
        () => _repository.assignGroupTask(groupCode, taskId, memberId),
        invalidate: () => _invalidateGroupTasks(groupCode),
      );

  Future<bool> linkGroupTaskToRequirement(
    String groupCode,
    int taskId,
    int requirementId,
  ) =>
      _run(
        () => _repository.linkGroupTaskToRequirement(
          groupCode,
          taskId,
          requirementId,
        ),
        invalidate: () => _invalidateGroupTasks(groupCode),
      );

  Future<bool> moveGroupTaskToSprint(
    String groupCode,
    int taskId,
    int sprintId,
  ) =>
      _run(
        () => _repository.moveGroupTaskToSprint(
          groupCode,
          taskId,
          sprintId,
        ),
        invalidate: () => _invalidateGroupTasks(groupCode),
      );

  Future<bool> deleteGroupTask(String groupCode, int taskId) => _run(
        () => _repository.deleteGroupTask(groupCode, taskId),
        invalidate: () => _invalidateGroupTasks(groupCode),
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

  void _invalidatePersonalTasks() {
    _ref.invalidate(task.myTasksProvider);
    _ref.invalidate(dashboard.studentDashboardProvider);
  }

  void _invalidateGroupTasks(String groupCode) {
    _ref.invalidate(task.groupTasksProvider(groupCode));
  }
}
