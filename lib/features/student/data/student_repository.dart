import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_client.dart';
import 'models/student_models.dart';

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepository(ref.read(dioProvider));
});

class StudentRepository {
  StudentRepository(this._dio);

  final Dio _dio;

  Future<StudentDashboard> getDashboard() async {
    try {
      final responses = await Future.wait([
        _dio.get<JsonMap>('/students/statistics'),
        _dio.get<JsonMap>('/students/statistics/tasks-by-status'),
        _dio.get<JsonMap>('/students/statistics/tasks'),
        _dio.get<JsonMap>('/students/statistics/commits'),
      ]);
      return StudentDashboard(
        overview: PersonalOverview.fromJson(_map(responses[0].data)),
        tasksByStatus: TaskStatusStats.fromJson(_map(responses[1].data)),
        taskStats: PersonalTaskStats.fromJson(_map(responses[2].data)),
        commitStats: CommitStats.fromJson(_map(responses[3].data)),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<StudentGroup?> getMyGroup() async {
    try {
      final response = await _dio.get<JsonMap>('/students/my-group');
      return StudentGroup.fromJson(_map(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw ApiException.fromDio(error);
    }
  }

  Future<StudentProfile> getProfile() async {
    try {
      final response = await _dio.get<JsonMap>('/students/profile');
      return StudentProfile.fromJson(_map(response.data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<StudentProfile> updateProfile({
    required String phone,
    required String githubUsername,
    required String jiraAccountId,
  }) async {
    try {
      final response = await _dio.put<JsonMap>(
        '/students/profile',
        data: {
          'phone': phone.trim().isEmpty ? null : phone.trim(),
          'githubUsername':
              githubUsername.trim().isEmpty ? null : githubUsername.trim(),
          'jiraAccountId':
              jiraAccountId.trim().isEmpty ? null : jiraAccountId.trim(),
        },
      );
      return StudentProfile.fromJson(_map(response.data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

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

  Future<String> generateCommitLine({
    required int taskId,
    String? jiraIssueKey,
    String? customMessage,
  }) async {
    try {
      final response = await _dio.post<JsonMap>(
        '/students/commit-line',
        data: {
          'taskId': taskId,
          'jiraIssueKey': jiraIssueKey,
          'customMessage': customMessage,
        },
      );
      final data = _map(response.data);
      return (data['commitLine'] ?? data['suggestion'] ?? '').toString();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<JsonMap>> getGroupIssues(String groupCode) =>
      _getList('/jira/groups/$groupCode/issues');

  Future<JsonMap> getIssue(String issueKey) =>
      _getMap('/jira/issues/${Uri.encodeComponent(issueKey)}');

  Future<JsonMap> getIssueSyncStatus(String groupCode) =>
      _getMap('/jira/groups/$groupCode/sync-status');

  Future<void> syncGroupIssues(String groupCode) =>
      _request(() => _dio.post<void>('/jira/groups/$groupCode/sync'));

  Future<List<JsonMap>> getGroupRequirements(String groupCode) =>
      _getList('/students/groups/$groupCode/requirements');

  Future<void> createRequirement(String groupCode, JsonMap data) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/requirements',
          data: data,
        ),
      );

  Future<void> updateRequirement(
    String groupCode,
    int requirementId,
    JsonMap data,
  ) =>
      _request(
        () => _dio.put<void>(
          '/students/groups/$groupCode/requirements/$requirementId',
          data: data,
        ),
      );

  Future<void> deleteRequirement(String groupCode, int requirementId) =>
      _request(
        () => _dio.delete<void>(
          '/students/groups/$groupCode/requirements/$requirementId',
        ),
      );

  Future<void> importRequirements(String groupCode) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/requirements/import-from-jira',
        ),
      );

  Future<List<StudentTask>> getGroupTasks(String groupCode) async {
    final data = await _getList('/students/groups/$groupCode/tasks');
    return data.map(StudentTask.fromJson).toList(growable: false);
  }

  Future<void> createGroupTask(String groupCode, JsonMap data) => _request(
        () => _dio.post<void>('/students/groups/$groupCode/tasks', data: data),
      );

  Future<void> createGroupTaskFromJira(String groupCode, JsonMap data) =>
      _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/tasks/from-jira',
          data: data,
        ),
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

  Future<JsonMap> getGroupCommitStatistics(
    String groupCode, {
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      _getMap(
        '/students/groups/$groupCode/commit-statistics',
        queryParameters: {
          if (startDate != null) 'startDate': _apiDate(startDate),
          if (endDate != null) 'endDate': _apiDate(endDate),
        },
      );

  Future<List<JsonMap>> getSrsDocuments(String groupCode) =>
      _getList('/students/groups/$groupCode/srs-documents');

  Future<JsonMap> getSrsDocument(String groupCode, int documentId) =>
      _getMap('/students/groups/$groupCode/srs-documents/$documentId');

  Future<void> generateSrsDocument(String groupCode, JsonMap data) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/srs-documents/generate',
          data: data,
        ),
      );

  Future<JsonMap> generateSrsDocumentAi(String groupCode, JsonMap data) =>
      _postMap(
        '/students/groups/$groupCode/srs-documents/generate-ai',
        data,
      );

  Future<void> updateSrsDocument(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _request(
        () => _dio.put<void>(
          '/students/groups/$groupCode/srs-documents/$documentId',
          data: data,
        ),
      );

  Future<void> regenerateSrsDocument(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/srs-documents/$documentId/regenerate',
          data: data,
        ),
      );

  Future<String> downloadSrsHtml(String groupCode, int documentId) async {
    try {
      final response = await _dio.get<String>(
        '/students/groups/$groupCode/srs-documents/$documentId/download',
        options: Options(responseType: ResponseType.plain),
      );
      return response.data ?? '';
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<int>> downloadSrsDoc(String groupCode, int documentId) async {
    try {
      final response = await _dio.get<List<int>>(
        '/students/groups/$groupCode/srs-documents/$documentId/download/doc',
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? const [];
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<JsonMap>> getProgressReports(String groupCode) =>
      _getList('/students/groups/$groupCode/progress-reports');

  Future<JsonMap> getProgressReportTemplate(String groupCode) =>
      _getMap('/students/groups/$groupCode/progress-reports/template');

  Future<void> createProgressReport(String groupCode, JsonMap data) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/progress-reports',
          data: data,
        ),
      );

  Future<List<int>> exportProgressReport(
    String groupCode,
    int reportId,
    String format,
  ) async {
    try {
      final response = await _dio.get<List<int>>(
        '/students/groups/$groupCode/progress-reports/$reportId/export',
        queryParameters: {'format': format},
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? const [];
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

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

  Future<JsonMap> _getMap(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<JsonMap>(
        path,
        queryParameters: queryParameters,
      );
      return _map(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<JsonMap> _postMap(String path, JsonMap data) async {
    try {
      final response = await _dio.post<JsonMap>(path, data: data);
      return _map(response.data);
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

  static String _apiDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
