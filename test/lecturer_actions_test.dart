import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/lecturer/data/repository/lecturer_repository.dart';
import 'package:jgms_mobile/features/lecturer/presentation/providers/lecturer_actions.dart';

void main() {
  test('lecturer action adds group members and returns to data state',
      () async {
    final requests = <RequestOptions>[];
    final container = ProviderContainer(
      overrides: [
        lecturerRepositoryProvider.overrideWithValue(
          LecturerRepository(_recordingDio(requests)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(lecturerActionsProvider.notifier)
        .addGroupMembers('SE1234', ['student@example.com']);

    expect(result, isTrue);
    expect(container.read(lecturerActionsProvider), isA<AsyncData<void>>());
    expect(requests.single.method, 'POST');
    expect(requests.single.path, '/lecturers/groups/SE1234/members');
  });
}

Dio _recordingDio(List<RequestOptions> requests) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(
          Response<void>(
            requestOptions: options,
            statusCode: 200,
          ),
        );
      },
    ),
  );
  return dio;
}
