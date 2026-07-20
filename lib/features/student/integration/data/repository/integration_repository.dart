import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';
import '../../../../jira/data/models/jira_oauth_models.dart';

final integrationRepositoryProvider = Provider<IntegrationRepository>((ref) {
  return IntegrationRepository(ref.read(dioProvider));
});

class IntegrationRepository {
  IntegrationRepository(this._dio);

  final Dio _dio;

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

  Future<List<JsonMap>> getPersonalCommits({int? projectId}) => _getList(
        '/students/commits',
        queryParameters: {
          if (projectId != null) 'projectId': projectId,
        },
      );

  Future<JsonMap> syncGroupToJira(String groupCode) =>
      _postMap('/students/groups/$groupCode/sync-to-jira');

  Future<JsonMap> configureGroupJiraIntegration(
    String groupCode,
    JiraOAuthTokens tokens,
    String projectKey,
  ) async {
    try {
      final response = await _dio.post<JsonMap>(
        '/jira/groups/${Uri.encodeComponent(groupCode)}/integration',
        data: tokens.toIntegrationJson(projectKey),
      );
      return _map(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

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

  Future<List<JsonMap>> _getList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return (response.data ?? const [])
          .whereType<JsonMap>()
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<JsonMap> _postMap(String path) async {
    try {
      final response = await _dio.post<JsonMap>(path);
      return _map(response.data);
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
