import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';
import '../../../data/repository/admin_api_client.dart';

final adminUserRepositoryProvider = Provider<AdminUserRepository>((ref) {
  return AdminUserRepository(AdminApiClient(ref.read(dioProvider)));
});

class AdminUserRepository {
  AdminUserRepository(this._api);

  final AdminApiClient _api;

  Future<List<JsonMap>> getUsers() => _api.getList('/admin/users');

  Future<List<JsonMap>> getUsersByRole(String role) =>
      _api.getList('/admin/users/role/${Uri.encodeComponent(role)}');

  Future<List<JsonMap>> searchUsers({String? query, String? role}) =>
      _api.getList(
        '/admin/users/search',
        queryParameters: {
          if (query != null && query.isNotEmpty) 'q': query,
          if (role != null && role.isNotEmpty) 'role': role,
        },
      );

  Future<JsonMap> getUser(String identifier) =>
      _api.getMap('/admin/users/${Uri.encodeComponent(identifier)}');

  Future<void> createUser(JsonMap data) =>
      _api.request('POST', '/admin/users', data: data);

  Future<void> updateUser(String identifier, JsonMap data) => _api.request(
        'PUT',
        '/admin/users/${Uri.encodeComponent(identifier)}',
        data: data,
      );

  Future<void> deleteUser(String identifier) => _api.request(
        'DELETE',
        '/admin/users/${Uri.encodeComponent(identifier)}',
      );

  Future<void> setStatus(String identifier, String status) => _api.request(
        'PATCH',
        '/admin/users/${Uri.encodeComponent(identifier)}/status',
        data: {'status': status},
      );

  Future<void> setGithub(String identifier, String username) => _api.request(
        'POST',
        '/admin/users/${Uri.encodeComponent(identifier)}/github',
        data: {'githubUsername': username},
      );

  Future<void> removeGithub(String identifier) => _api.request(
        'DELETE',
        '/admin/users/${Uri.encodeComponent(identifier)}/github',
      );

  Future<void> setJira(String identifier, String accountId) => _api.request(
        'POST',
        '/admin/users/${Uri.encodeComponent(identifier)}/jira',
        data: {'jiraAccountId': accountId},
      );

  Future<void> removeJira(String identifier) => _api.request(
        'DELETE',
        '/admin/users/${Uri.encodeComponent(identifier)}/jira',
      );
}
