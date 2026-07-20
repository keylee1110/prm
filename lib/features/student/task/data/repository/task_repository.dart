import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';
import '../models/student_task.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(ref.read(dioProvider));
});

class TaskRepository {
  TaskRepository(this._dio);

  final Dio _dio;

  Future<List<StudentTask>> getMyTasks() async {
    final data = await _getList('/students/tasks');
    return data.map(StudentTask.fromJson).toList(growable: false);
  }

  Future<StudentTask> getTask(int taskId) async {
    try {
      final response = await _dio.get<JsonMap>('/students/tasks/$taskId');
      return StudentTask.fromJson(_map(response.data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> updateTaskStatus(int taskId, String status) => _request(
        () => _dio.put<void>(
          '/students/tasks/$taskId/status',
          data: {'status': status, 'notes': ''},
        ),
      );

  Future<void> completeTask(int taskId) =>
      _request(() => _dio.post<void>('/students/tasks/$taskId/complete'));

  Future<List<StudentTask>> getGroupTasks(String groupCode) async {
    final data = await _getList('/students/groups/$groupCode/tasks');
    return data.map(StudentTask.fromJson).toList(growable: false);
  }

  Future<void> createGroupTask(String groupCode, JsonMap data) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/tasks',
          data: data,
        ),
      );

  Future<void> createGroupTaskFromJira(String groupCode, JsonMap data) =>
      _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/tasks/from-jira',
          data: data,
        ),
      );

  Future<void> importAssignedTasksFromJira(String groupCode) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/tasks/import-assigned-from-jira',
        ),
      );

  Future<void> assignGroupTask(
    String groupCode,
    int taskId,
    int memberId,
  ) =>
      _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/tasks/$taskId/assign',
          data: {'memberId': memberId},
        ),
      );

  Future<StudentTask> linkGroupTaskToRequirement(
    String groupCode,
    int taskId,
    int requirementId,
  ) =>
      _updateGroupTaskRelation(
        '/students/groups/$groupCode/tasks/$taskId/requirement',
        {'requirementId': requirementId},
      );

  Future<StudentTask> moveGroupTaskToSprint(
    String groupCode,
    int taskId,
    int sprintId,
  ) =>
      _updateGroupTaskRelation(
        '/students/groups/$groupCode/tasks/$taskId/sprint',
        {'sprintId': sprintId},
      );

  Future<void> updateGroupTask(
    String groupCode,
    int taskId,
    JsonMap data,
  ) =>
      _request(
        () => _dio.put<void>(
          '/students/groups/$groupCode/tasks/$taskId',
          data: data,
        ),
      );

  Future<void> deleteGroupTask(String groupCode, int taskId) => _request(
        () => _dio.delete<void>(
          '/students/groups/$groupCode/tasks/$taskId',
        ),
      );

  Future<List<JsonMap>> _getList(String path) async {
    try {
      final response = await _dio.get<List<dynamic>>(path);
      return (response.data ?? const [])
          .whereType<JsonMap>()
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<StudentTask> _updateGroupTaskRelation(
    String path,
    JsonMap data,
  ) async {
    try {
      final response = await _dio.put<JsonMap>(path, data: data);
      return StudentTask.fromJson(_map(response.data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> _request(Future<Response<void>> Function() request) async {
    try {
      await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static JsonMap _map(dynamic data) =>
      data is JsonMap ? data : <String, dynamic>{};
}
