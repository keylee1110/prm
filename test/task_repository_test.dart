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
}
