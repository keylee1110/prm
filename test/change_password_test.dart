import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/auth/data/auth_repository.dart';
import 'package:jgms_mobile/features/auth/presentation/providers/change_password_actions.dart';

void main() {
  test('change password sends the Swagger request contract', () async {
    final requests = <RequestOptions>[];
    final repository = AuthRepository(_successfulDio(requests));

    await repository.changePassword(
      currentPassword: 'current-password',
      newPassword: 'new-password',
    );

    final request = requests.single;
    expect(request.method, 'PUT');
    expect(request.path, '/auth/change-password');
    expect(request.data, {
      'currentPassword': 'current-password',
      'newPassword': 'new-password',
    });
  });

  test('change password action returns to data state after success', () async {
    final requests = <RequestOptions>[];
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          AuthRepository(_successfulDio(requests)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(changePasswordActionsProvider.notifier)
        .changePassword(
          currentPassword: 'current-password',
          newPassword: 'new-password',
        );

    expect(result, isTrue);
    expect(
      container.read(changePasswordActionsProvider),
      isA<AsyncData<void>>(),
    );
    expect(requests.single.path, '/auth/change-password');
  });

  test('change password action exposes request failures', () async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          AuthRepository(_failingDio()),
        ),
      ],
    );
    addTearDown(container.dispose);

    final result = await container
        .read(changePasswordActionsProvider.notifier)
        .changePassword(
          currentPassword: 'wrong-password',
          newPassword: 'new-password',
        );

    expect(result, isFalse);
    expect(container.read(changePasswordActionsProvider).hasError, isTrue);
  });
}

Dio _successfulDio(List<RequestOptions> requests) {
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

Dio _failingDio() {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.reject(
          DioException(
            requestOptions: options,
            response: Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 400,
              data: const {'message': 'Current password is incorrect'},
            ),
            type: DioExceptionType.badResponse,
          ),
        );
      },
    ),
  );
  return dio;
}
