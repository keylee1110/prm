import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/student/task/data/repository/task_repository.dart';

void main() {
  test('imports assigned Jira tasks using the group endpoint', () async {
    late RequestOptions capturedRequest;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedRequest = options;
            handler.resolve(
              Response<void>(
                requestOptions: options,
                statusCode: 200,
              ),
            );
          },
        ),
      );

    await TaskRepository(dio).importAssignedTasksFromJira('SE1234');

    expect(capturedRequest.method, 'POST');
    expect(
      capturedRequest.path,
      '/students/groups/SE1234/tasks/import-assigned-from-jira',
    );
  });

  test('assigns a task to a group member with the Swagger payload', () async {
    final requests = <RequestOptions>[];

    await TaskRepository(_recordingDio(requests)).assignGroupTask(
      'SE1234',
      42,
      9,
    );

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/students/groups/SE1234/tasks/42/assign');
    expect(request.data, {'memberId': 9});
  });

  test('links a task to a requirement and returns the updated task', () async {
    final requests = <RequestOptions>[];
    final repository = TaskRepository(
      _recordingDio(
        requests,
        responseData: <String, dynamic>{
          'taskId': 42,
          'title': 'Implement API',
          'requirementId': 7,
        },
      ),
    );

    final task = await repository.linkGroupTaskToRequirement(
      'SE1234',
      42,
      7,
    );

    final request = requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/students/groups/SE1234/tasks/42/requirement');
    expect(request.data, {'requirementId': 7});
    expect(task.taskId, 42);
    expect(task.requirementId, 7);
  });

  test('moves a task to a Jira sprint with zero supporting backlog', () async {
    final requests = <RequestOptions>[];
    final repository = TaskRepository(
      _recordingDio(
        requests,
        responseData: <String, dynamic>{
          'taskId': 42,
          'title': 'Implement API',
        },
      ),
    );

    await repository.moveGroupTaskToSprint('SE1234', 42, 0);

    final request = requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/students/groups/SE1234/tasks/42/sprint');
    expect(request.data, {'sprintId': 0});
  });
}

Dio _recordingDio(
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
