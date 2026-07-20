import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/admin/data/repository/admin_api_client.dart';
import 'package:jgms_mobile/features/admin/group/data/repository/admin_group_repository.dart';
import 'package:jgms_mobile/features/admin/integration/data/repository/admin_integration_repository.dart';
import 'package:jgms_mobile/features/admin/project/data/repository/admin_project_repository.dart';
import 'package:jgms_mobile/features/admin/user/data/repository/admin_user_repository.dart';

void main() {
  test('admin user repository preserves all web contracts', () async {
    final requests = <RequestOptions>[];
    final repository = AdminUserRepository(AdminApiClient(_adminDio(requests)));

    await repository.getUsers();
    await repository.getUsersByRole('student role');
    await repository.searchUsers(query: 'an', role: 'STUDENT');
    await repository.getUser('user 1');
    await repository.createUser({'email': 'user@example.com'});
    await repository.updateUser('user 1', {'fullName': 'User'});
    await repository.deleteUser('user 1');
    await repository.setStatus('user 1', 'active');
    await repository.setGithub('user 1', 'github-user');
    await repository.removeGithub('user 1');
    await repository.setJira('user 1', 'jira-id');
    await repository.removeJira('user 1');

    expect(requests, hasLength(12));
    expect(requests[1].path, '/admin/users/role/student%20role');
    expect(requests[2].queryParameters, {'q': 'an', 'role': 'STUDENT'});
    expect(requests[7].method, 'PATCH');
    expect(requests[7].data, {'status': 'active'});
    expect(requests[11].path, '/admin/users/user%201/jira');
  });

  test('admin group and project repositories preserve web contracts', () async {
    final requests = <RequestOptions>[];
    final api = AdminApiClient(_adminDio(requests));
    final groups = AdminGroupRepository(api);
    final projects = AdminProjectRepository(api);

    await groups.getGroups();
    await groups.getGroup('SE 1');
    await groups.createGroup({'groupCode': 'SE1'});
    await groups.updateGroup('SE 1', {'groupName': 'Group'});
    await groups.deleteGroup('SE 1');
    await groups.getLecturers();
    await groups.getAvailableStudents();
    await groups.addMembers('SE 1', {
      'studentIds': [1]
    });
    await groups.removeMember('SE 1', 'student 1');
    await groups.clearMembers('SE 1');
    await projects.getProjects();
    await projects.getProjectForGroup('SE 1');
    await projects.createProject('SE 1', {'projectName': 'JGMS'});
    await projects.updateProject('SE 1', {'projectName': 'JGMS 2'});
    await projects.deleteProject('SE 1');
    await projects.linkGithub('SE 1', {'repoOwner': 'owner'});
    await projects.updateGithub('SE 1', {'repoOwner': 'new-owner'});

    expect(requests, hasLength(17));
    expect(requests[1].path, '/admin/groups/SE%201');
    expect(requests[8].path, '/admin/groups/SE%201/members/student%201');
    expect(requests[9].method, 'DELETE');
    expect(requests[9].path, '/admin/groups/SE%201/members');
    expect(requests[14].method, 'DELETE');
    expect(requests[14].path, '/admin/groups/SE%201/project');
    expect(
        requests[16].path, '/admin/groups/SE%201/project/integrations/github');
    expect(requests[16].method, 'PUT');
    expect(requests[16].data, {'repoOwner': 'new-owner'});
  });

  test('admin integration repository preserves web contracts', () async {
    final requests = <RequestOptions>[];
    final repository = AdminIntegrationRepository(
      AdminApiClient(_adminDio(requests)),
    );

    await repository.getIntegrations();
    await repository.testIntegration('github');
    await repository.getGithubIntegration(7);
    await repository.configureGithub('SE 1', {'apiToken': 'secret'});
    await repository.syncGithub(7, force: true);
    await repository.getJiraIntegration('SE 1');
    await repository.configureJira('SE 1', {'apiToken': 'secret'});
    await repository.updateJira('SE 1', {'apiToken': 'new-secret'});
    await repository.deleteJira('SE 1');
    await repository.testJira('SE 1');
    await repository.syncJira('SE 1');
    await repository.getAllJiraIntegrations();

    expect(requests, hasLength(12));
    expect(requests[1].queryParameters, {'integrationType': 'github'});
    expect(requests[4].data, {'forceFullResync': true});
    expect(requests[10].path, '/jira/groups/SE%201/sync');
    expect(requests[11].path, '/jira/integrations');
  });
}

Dio _adminDio(List<RequestOptions> requests) {
  const listPaths = {
    '/admin/users',
    '/admin/users/role/student%20role',
    '/admin/users/search',
    '/admin/groups',
    '/admin/lecturers',
    '/admin/students/available',
    '/admin/projects',
    '/admin/integrations',
    '/jira/integrations',
  };
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: options.method == 'GET'
                ? (listPaths.contains(options.path)
                    ? <dynamic>[]
                    : <String, dynamic>{})
                : null,
          ),
        );
      },
    ),
  );
  return dio;
}
