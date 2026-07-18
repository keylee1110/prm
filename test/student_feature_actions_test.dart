import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/core/network/api_exception.dart';
import 'package:jgms_mobile/features/student/integration/data/repository/integration_repository.dart';
import 'package:jgms_mobile/features/student/integration/presentation/providers/integration_actions.dart';
import 'package:jgms_mobile/features/student/profile/data/repository/profile_repository.dart';
import 'package:jgms_mobile/features/student/profile/presentation/providers/profile_actions.dart';
import 'package:jgms_mobile/features/student/task/data/repository/task_repository.dart';
import 'package:jgms_mobile/features/student/task/presentation/providers/task_actions.dart';

void main() {
  test('task action completes a task and returns to data state', () async {
    final requests = <RequestOptions>[];
    final container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(
          TaskRepository(_successfulDio(requests)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result =
        await container.read(taskActionsProvider.notifier).completeTask(42);

    expect(result, isTrue);
    expect(container.read(taskActionsProvider), isA<AsyncData<void>>());
    expect(requests.single.method, 'POST');
    expect(requests.single.path, '/students/tasks/42/complete');
  });

  test('task action exposes an API failure and returns false', () async {
    final container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(
          TaskRepository(_failingDio(statusCode: 503)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(taskActionsProvider.notifier)
        .importAssignedTasksFromJira('SE1234');

    final state = container.read(taskActionsProvider);
    expect(result, isFalse);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ApiException>());
    expect((state.error! as ApiException).statusCode, 503);
  });

  test('profile action delegates the update and returns to data state',
      () async {
    final requests = <RequestOptions>[];
    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          ProfileRepository(
            _successfulDio(requests, responseData: <String, dynamic>{}),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result =
        await container.read(profileActionsProvider.notifier).updateProfile(
              phone: '0901234567',
              githubUsername: 'student',
              jiraAccountId: 'jira-user',
            );

    expect(result, isTrue);
    expect(container.read(profileActionsProvider), isA<AsyncData<void>>());
    expect(requests.single.method, 'PUT');
    expect(requests.single.path, '/students/profile');
  });

  test('integration action syncs the selected group', () async {
    final requests = <RequestOptions>[];
    final container = ProviderContainer(
      overrides: [
        integrationRepositoryProvider.overrideWithValue(
          IntegrationRepository(_successfulDio(requests)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(integrationActionsProvider.notifier)
        .syncIssues('SE1234');

    expect(result, isTrue);
    expect(container.read(integrationActionsProvider), isA<AsyncData<void>>());
    expect(requests.single.method, 'POST');
    expect(requests.single.path, '/jira/groups/SE1234/sync');
  });
}

Dio _successfulDio(
  List<RequestOptions> requests, {
  Object? responseData,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: responseData,
          ),
        );
      },
    ),
  );
  return dio;
}

Dio _failingDio({required int statusCode}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: statusCode,
              data: const {'message': 'Service unavailable'},
            ),
            type: DioExceptionType.badResponse,
          ),
        );
      },
    ),
  );
  return dio;
}
