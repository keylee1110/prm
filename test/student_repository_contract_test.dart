import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/student/integration/data/repository/integration_repository.dart';
import 'package:jgms_mobile/features/student/profile/data/repository/profile_repository.dart';
import 'package:jgms_mobile/features/student/report/data/repository/report_repository.dart';
import 'package:jgms_mobile/features/student/requirement/data/repository/requirement_repository.dart';

void main() {
  test('profile update trims values and maps blank GitHub to null', () async {
    final requests = <RequestOptions>[];
    final repository = ProfileRepository(_recordingDio(requests));

    await repository.updateProfile(
      phone: ' 0901234567 ',
      jiraAccountId: ' jira-user ',
      githubUsername: '   ',
    );

    final request = requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/students/profile');
    expect(request.data, {
      'phone': '0901234567',
      'githubUsername': null,
      'jiraAccountId': 'jira-user',
    });
  });

  test('requirement import targets the selected group', () async {
    final requests = <RequestOptions>[];
    final repository = RequirementRepository(_recordingDio(requests));

    await repository.importRequirements('SE1234');

    final request = requests.single;
    expect(request.method, 'POST');
    expect(
      request.path,
      '/students/groups/SE1234/requirements/import-from-jira',
    );
  });

  test('report export requests PDF bytes for the selected report', () async {
    final requests = <RequestOptions>[];
    final repository = ReportRepository(
      _recordingDio(requests, responseData: <int>[1, 2, 3]),
    );

    final bytes = await repository.exportProgressReport('SE1234', 7, 'pdf');

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/students/groups/SE1234/progress-reports/7/export');
    expect(request.queryParameters, {'format': 'pdf'});
    expect(request.responseType, ResponseType.bytes);
    expect(bytes, <int>[1, 2, 3]);
  });

  test('commit-line generation sends the task context and reads the result',
      () async {
    final requests = <RequestOptions>[];
    final repository = IntegrationRepository(
      _recordingDio(
        requests,
        responseData: <String, dynamic>{'commitLine': 'feat: finish task'},
      ),
    );

    final commitLine = await repository.generateCommitLine(
      taskId: 42,
      jiraIssueKey: 'JGMS-42',
      customMessage: 'finish task',
    );

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/students/commit-line');
    expect(request.data, {
      'taskId': 42,
      'jiraIssueKey': 'JGMS-42',
      'customMessage': 'finish task',
    });
    expect(commitLine, 'feat: finish task');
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
