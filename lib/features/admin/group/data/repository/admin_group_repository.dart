import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';
import '../../../data/repository/admin_api_client.dart';

final adminGroupRepositoryProvider = Provider<AdminGroupRepository>((ref) {
  return AdminGroupRepository(AdminApiClient(ref.read(dioProvider)));
});

class AdminGroupRepository {
  AdminGroupRepository(this._api);

  final AdminApiClient _api;

  Future<List<JsonMap>> getGroups() => _api.getList('/admin/groups');
  Future<JsonMap> getGroup(String code) =>
      _api.getMap('/admin/groups/${Uri.encodeComponent(code)}');
  Future<void> createGroup(JsonMap data) =>
      _api.request('POST', '/admin/groups', data: data);
  Future<void> updateGroup(String code, JsonMap data) => _api.request(
        'PUT',
        '/admin/groups/${Uri.encodeComponent(code)}',
        data: data,
      );
  Future<void> deleteGroup(String code) =>
      _api.request('DELETE', '/admin/groups/${Uri.encodeComponent(code)}');
  Future<List<JsonMap>> getLecturers() => _api.getList('/admin/lecturers');
  Future<List<JsonMap>> getAvailableStudents() =>
      _api.getList('/admin/students/available');
  Future<void> addMembers(String code, JsonMap data) => _api.request(
        'POST',
        '/admin/groups/${Uri.encodeComponent(code)}/members',
        data: data,
      );
  Future<void> removeMember(String code, String studentIdentifier) =>
      _api.request(
        'DELETE',
        '/admin/groups/${Uri.encodeComponent(code)}/members/'
            '${Uri.encodeComponent(studentIdentifier)}',
      );
  Future<void> clearMembers(String code) => _api.request(
        'DELETE',
        '/admin/groups/${Uri.encodeComponent(code)}/members',
      );
}
