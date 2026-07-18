import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/admin/data/repository/admin_api_client.dart';
import 'package:jgms_mobile/features/admin/integration/data/repository/admin_integration_repository.dart';
import 'package:jgms_mobile/features/admin/integration/presentation/providers/admin_integration_actions.dart';

void main() {
  test('admin integration test action uses safe test endpoint', () async {
    late RequestOptions captured;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          captured = options;
          handler.resolve(
            Response<void>(requestOptions: options, statusCode: 200),
          );
        },
      ),
    );
    final container = ProviderContainer(
      overrides: [
        adminIntegrationRepositoryProvider.overrideWithValue(
          AdminIntegrationRepository(AdminApiClient(dio)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final success = await container
        .read(adminIntegrationActionsProvider.notifier)
        .testIntegration('github');

    expect(success, isTrue);
    expect(captured.path, '/admin/integrations/test');
    expect(captured.queryParameters, {'integrationType': 'github'});
    expect(container.read(adminIntegrationActionsProvider).hasValue, isTrue);
  });
}
