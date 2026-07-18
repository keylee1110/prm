import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/lecturer/data/repository/lecturer_repository.dart';

void main() {
  test('lecturer repository covers the nine web API operations', () async {
    final requests = <RequestOptions>[];
    final repository = LecturerRepository(_lecturerDio(requests));

    final profile = await repository.getProfile();
    final groups = await repository.getGroups();
    final group = await repository.getGroup('SE 1234');
    await repository.getGroupMembers('SE 1234');
    await repository.getGroupRequirements('SE 1234');
    await repository.getGroupTasks('SE 1234');
    await repository.getProgressReports('SE 1234');
    final bytes = await repository.exportProgressReport('SE 1234', 7, 'pdf');
    final statistics = await repository.getCommitStatistics('SE 1234');

    expect(profile.fullName, 'Lecturer User');
    expect(groups.single.groupCode, 'SE1234');
    expect(group.memberCount, 1);
    expect(bytes, <int>[1, 2, 3]);
    expect(statistics.totalCommits, 12);
    expect(statistics.members.single.commitFrequency, 1.5);
    expect(
      requests.map((request) => request.path),
      [
        '/lecturers/profile',
        '/lecturers/groups',
        '/lecturers/groups/SE%201234',
        '/lecturers/groups/SE%201234/members',
        '/lecturers/groups/SE%201234/requirements',
        '/lecturers/groups/SE%201234/tasks',
        '/lecturers/groups/SE%201234/progress-reports',
        '/lecturers/groups/SE%201234/progress-reports/7/export',
        '/lecturers/groups/SE%201234/commit-statistics',
      ],
    );
    final exportRequest = requests[7];
    expect(exportRequest.method, 'GET');
    expect(exportRequest.queryParameters, {'format': 'pdf'});
    expect(exportRequest.responseType, ResponseType.bytes);
  });
}

Dio _lecturerDio(List<RequestOptions> requests) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        Object data;
        if (options.responseType == ResponseType.bytes) {
          data = <int>[1, 2, 3];
        } else if (options.path == '/lecturers/profile') {
          data = <String, dynamic>{
            'userId': '5',
            'fullName': 'Lecturer User',
            'email': 'lecturer@example.com',
            'role': 'lecturer',
            'status': 'active',
          };
        } else if (options.path == '/lecturers/groups') {
          data = <dynamic>[
            <String, dynamic>{
              'groupId': 1,
              'groupCode': 'SE1234',
              'projectName': 'JGMS',
              'memberCount': 4,
            },
          ];
        } else if (options.path.endsWith('/commit-statistics')) {
          data = <String, dynamic>{
            'groupCode': 'SE1234',
            'totalCommits': '12',
            'totalAdditions': 100,
            'totalDeletions': 20,
            'members': <dynamic>[
              <String, dynamic>{
                'userId': 9,
                'userName': 'Student User',
                'totalCommits': 12,
                'commitFrequency': '1.5',
              },
            ],
          };
        } else if (options.path == '/lecturers/groups/SE%201234') {
          data = <String, dynamic>{
            'groupId': 1,
            'groupCode': 'SE 1234',
            'members': <dynamic>[
              <String, dynamic>{
                'memberId': 2,
                'userId': 9,
                'userName': 'Student User',
                'email': 'student@example.com',
                'isLeader': true,
              },
            ],
          };
        } else {
          data = <dynamic>[];
        }
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: data,
          ),
        );
      },
    ),
  );
  return dio;
}
