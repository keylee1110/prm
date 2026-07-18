import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';
import '../../../data/repository/admin_api_client.dart';

final adminIntegrationRepositoryProvider =
    Provider<AdminIntegrationRepository>((ref) {
  return AdminIntegrationRepository(AdminApiClient(ref.read(dioProvider)));
});

class AdminIntegrationRepository {
  AdminIntegrationRepository(this._api);

  final AdminApiClient _api;

  Future<List<JsonMap>> getIntegrations() =>
      _api.getList('/admin/integrations');
  Future<void> testIntegration(String type) => _api.request(
        'POST',
        '/admin/integrations/test',
        queryParameters: {'integrationType': type},
      );
  Future<JsonMap> getGithubIntegration(int projectId) =>
      _api.getMap('/github/$projectId/integration');
  Future<void> configureGithub(String code, JsonMap data) => _api.request(
        'POST',
        '/admin/groups/${Uri.encodeComponent(code)}/project/integrations/github',
        data: data,
      );
  Future<void> syncGithub(int projectId, {bool force = false}) => _api.request(
        'POST',
        '/github/$projectId/sync',
        data: {'forceFullResync': force},
      );
  Future<JsonMap> getJiraIntegration(String code) =>
      _api.getMap('/jira/groups/${Uri.encodeComponent(code)}/integration');
  Future<void> configureJira(String code, JsonMap data) => _api.request(
        'POST',
        '/jira/groups/${Uri.encodeComponent(code)}/integration',
        data: data,
      );
  Future<void> updateJira(String code, JsonMap data) => _api.request(
        'PUT',
        '/jira/groups/${Uri.encodeComponent(code)}/integration',
        data: data,
      );
  Future<void> deleteJira(String code) => _api.request(
        'DELETE',
        '/jira/groups/${Uri.encodeComponent(code)}/integration',
      );
  Future<JsonMap> testJira(String code) =>
      _api.getMap('/jira/groups/${Uri.encodeComponent(code)}/integration/test');
  Future<void> syncJira(String code) => _api.request(
        'POST',
        '/jira/groups/${Uri.encodeComponent(code)}/sync',
      );
  Future<List<JsonMap>> getAllJiraIntegrations() =>
      _api.getList('/jira/integrations');
}
