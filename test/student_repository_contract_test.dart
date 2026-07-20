import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/student/integration/data/repository/integration_repository.dart';
import 'package:jgms_mobile/features/jira/data/models/jira_oauth_models.dart';
import 'package:jgms_mobile/features/student/group/data/repository/group_repository.dart';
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

  test('group project uses the leader-only Student endpoint', () async {
    final requests = <RequestOptions>[];
    final repository = GroupRepository(
      _recordingDio(
        requests,
        responseData: <String, dynamic>{'projectId': 3},
      ),
    );

    final project = await repository.getGroupProject('SE1234');

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/students/groups/SE1234/project');
    expect(project['projectId'], 3);
  });

  test('requirement reorder wraps hierarchy items in the request body',
      () async {
    final requests = <RequestOptions>[];
    final repository = RequirementRepository(
      _recordingDio(
        requests,
        responseData: <dynamic>[
          <String, dynamic>{'requirementId': 7},
        ],
      ),
    );
    final items = <Map<String, dynamic>>[
      {'requirementId': 7, 'order': 1},
    ];

    final requirements = await repository.reorderRequirements(
      'SE1234',
      items,
    );

    final request = requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/students/groups/SE1234/requirements/reorder');
    expect(request.data, {'items': items});
    expect(requirements.single['requirementId'], 7);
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

  test('report preview returns the HTML string from the Student endpoint',
      () async {
    final requests = <RequestOptions>[];
    final repository = ReportRepository(
      _recordingDio(requests, responseData: '<html>Preview</html>'),
    );

    final html = await repository.previewProgressReport('SE1234', 7);

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/students/groups/SE1234/progress-reports/7/preview');
    expect(html, '<html>Preview</html>');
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

  test('personal commits forwards the optional project filter', () async {
    final requests = <RequestOptions>[];
    final repository = IntegrationRepository(
      _recordingDio(requests, responseData: <dynamic>[]),
    );

    await repository.getPersonalCommits(projectId: 3);

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/students/commits');
    expect(request.queryParameters, {'projectId': 3});
  });

  test('group Jira push returns the backend synchronization summary', () async {
    final requests = <RequestOptions>[];
    final repository = IntegrationRepository(
      _recordingDio(
        requests,
        responseData: <String, dynamic>{
          'tasksSynced': 2,
          'requirementsSynced': 1,
        },
      ),
    );

    final result = await repository.syncGroupToJira('SE1234');

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/students/groups/SE1234/sync-to-jira');
    expect(result['tasksSynced'], 2);
  });

  test('group Jira integration sends OAuth tokens and project key', () async {
    final requests = <RequestOptions>[];
    final repository = IntegrationRepository(
      _recordingDio(
        requests,
        responseData: <String, dynamic>{'projectKey': 'JGMS'},
      ),
    );

    final result = await repository.configureGroupJiraIntegration(
      'SE 1234',
      const JiraOAuthTokens(
        cloudId: 'cloud-1',
        accessToken: 'jira-access',
        refreshToken: 'jira-refresh',
        expiresIn: 3600,
      ),
      'JGMS',
    );

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/jira/groups/SE%201234/integration');
    expect(request.data, {
      'cloudId': 'cloud-1',
      'accessToken': 'jira-access',
      'refreshToken': 'jira-refresh',
      'expiresIn': 3600,
      'projectKey': 'JGMS',
    });
    expect(result['projectKey'], 'JGMS');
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
