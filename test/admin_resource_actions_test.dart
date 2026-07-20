import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/admin/data/repository/admin_api_client.dart';
import 'package:jgms_mobile/features/admin/group/data/repository/admin_group_repository.dart';
import 'package:jgms_mobile/features/admin/group/presentation/providers/admin_group_actions.dart';
import 'package:jgms_mobile/features/admin/project/data/repository/admin_project_repository.dart';
import 'package:jgms_mobile/features/admin/project/presentation/providers/admin_project_actions.dart';

void main() {
  test('clear-members action uses the guarded admin endpoint', () async {
    final requests = <RequestOptions>[];
    final container = ProviderContainer(
      overrides: [
        adminGroupRepositoryProvider.overrideWithValue(
          AdminGroupRepository(AdminApiClient(_dio(requests))),
        ),
      ],
    );
    addTearDown(container.dispose);

    final success = await container
        .read(adminGroupActionsProvider.notifier)
        .clearMembers('SE 1');

    expect(success, isTrue);
    expect(requests.single.method, 'DELETE');
    expect(requests.single.path, '/admin/groups/SE%201/members');
    expect(container.read(adminGroupActionsProvider).hasValue, isTrue);
  });

  test('project actions delete project and update GitHub', () async {
    final requests = <RequestOptions>[];
    final container = ProviderContainer(
      overrides: [
        adminProjectRepositoryProvider.overrideWithValue(
          AdminProjectRepository(AdminApiClient(_dio(requests))),
        ),
      ],
    );
    addTearDown(container.dispose);

    final actions = container.read(adminProjectActionsProvider.notifier);
    expect(await actions.deleteProject('SE 1'), isTrue);
    expect(
      await actions.updateGithub('SE 1', {
        'repoOwner': 'owner',
        'repoName': 'repo',
      }),
      isTrue,
    );

    final mutations =
        requests.where((request) => request.method != 'GET').toList();
    expect(mutations, hasLength(2));
    expect(mutations[0].method, 'DELETE');
    expect(mutations[0].path, '/admin/groups/SE%201/project');
    expect(mutations[1].method, 'PUT');
    expect(
      mutations[1].path,
      '/admin/groups/SE%201/project/integrations/github',
    );
    expect(mutations[1].data, {'repoOwner': 'owner', 'repoName': 'repo'});
    expect(container.read(adminProjectActionsProvider).hasValue, isTrue);
  });
}

Dio _dio(List<RequestOptions> requests) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler
            .resolve(Response<void>(requestOptions: options, statusCode: 200));
      },
    ),
  );
  return dio;
}
