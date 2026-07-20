import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/auth/data/auth_repository.dart';
import 'package:jgms_mobile/features/auth/presentation/providers/registration_actions.dart';

void main() {
  test('student registration sends optional integration fields', () async {
    final requests = <RequestOptions>[];
    final repository = AuthRepository(_recordingDio(requests));

    await repository.registerStudent(
      email: 'student@example.com',
      password: 'password123',
      fullName: 'Student User',
      phone: '0901234567',
      studentCode: 'SE123456',
      githubUsername: 'student-user',
      jiraAccountId: '   ',
    );

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/auth/register');
    expect(request.data, {
      'email': 'student@example.com',
      'password': 'password123',
      'fullName': 'Student User',
      'phone': '0901234567',
      'studentCode': 'SE123456',
      'githubUsername': 'student-user',
      'jiraAccountId': null,
    });
  });

  test('lecturer registration uses the dedicated endpoint and payload',
      () async {
    final requests = <RequestOptions>[];
    final repository = AuthRepository(_recordingDio(requests));

    await repository.registerLecturer(
      email: 'lecturer@example.com',
      password: 'password123',
      fullName: 'Lecturer User',
      phone: '0901234567',
    );

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/auth/register/lecturer');
    expect(request.data, {
      'email': 'lecturer@example.com',
      'password': 'password123',
      'fullName': 'Lecturer User',
      'phone': '0901234567',
    });
  });

  test('registration action returns to data state after success', () async {
    final requests = <RequestOptions>[];
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          AuthRepository(_recordingDio(requests)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final success = await container
        .read(registrationActionsProvider.notifier)
        .registerLecturer(
          email: 'lecturer@example.com',
          password: 'password123',
          fullName: 'Lecturer User',
          phone: '0901234567',
        );

    expect(success, isTrue);
    expect(container.read(registrationActionsProvider), isA<AsyncData<void>>());
  });
}

Dio _recordingDio(List<RequestOptions> requests) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(
          Response<void>(requestOptions: options, statusCode: 200),
        );
      },
    ),
  );
  return dio;
}
