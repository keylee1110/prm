import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';
import '../../../data/repository/admin_api_client.dart';

final adminProjectRepositoryProvider = Provider<AdminProjectRepository>((ref) {
  return AdminProjectRepository(AdminApiClient(ref.read(dioProvider)));
});

class AdminProjectRepository {
  AdminProjectRepository(this._api);

  final AdminApiClient _api;

  Future<List<JsonMap>> getProjects() => _api.getList('/admin/projects');
  Future<JsonMap> getProjectForGroup(String code) =>
      _api.getMap('/admin/groups/${Uri.encodeComponent(code)}/project');
  Future<void> createProject(String code, JsonMap data) => _api.request(
        'POST',
        '/admin/groups/${Uri.encodeComponent(code)}/project',
        data: data,
      );
  Future<void> updateProject(String code, JsonMap data) => _api.request(
        'PUT',
        '/admin/groups/${Uri.encodeComponent(code)}/project',
        data: data,
      );
  Future<void> deleteProject(String code) => _api.request(
        'DELETE',
        '/admin/groups/${Uri.encodeComponent(code)}/project',
      );
  Future<void> linkGithub(String code, JsonMap data) => _api.request(
        'POST',
        '/admin/groups/${Uri.encodeComponent(code)}/project/integrations/github',
        data: data,
      );
  Future<void> updateGithub(String code, JsonMap data) => _api.request(
        'PUT',
        '/admin/groups/${Uri.encodeComponent(code)}/project/integrations/github',
        data: data,
      );
}
