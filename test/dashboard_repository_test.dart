import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/student/dashboard/data/repository/dashboard_repository.dart';

void main() {
  group('DashboardRepository', () {
    test('adds projectId only to the overview statistics request', () async {
      final requests = <RequestOptions>[];
      final repository = DashboardRepository(_recordingDio(requests));

      await repository.getDashboard(projectId: 42);

      expect(requests, hasLength(4));
      final overviewRequest = requests.singleWhere(
        (request) => request.path == '/students/statistics',
      );
      expect(overviewRequest.queryParameters, {'projectId': 42});
      expect(
        requests
            .where((request) => request.path != '/students/statistics')
            .every((request) => request.queryParameters.isEmpty),
        isTrue,
      );
    });

    test('keeps the overview request unfiltered without projectId', () async {
      final requests = <RequestOptions>[];
      final repository = DashboardRepository(_recordingDio(requests));

      await repository.getDashboard();

      final overviewRequest = requests.singleWhere(
        (request) => request.path == '/students/statistics',
      );
      expect(overviewRequest.queryParameters, isEmpty);
    });
  });
}

Dio _recordingDio(List<RequestOptions> requests) {
  return Dio(BaseOptions(baseUrl: 'https://example.test/api'))
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              data: const {},
              statusCode: 200,
            ),
          );
        },
      ),
    );
}
