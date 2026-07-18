import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/auth/data/auth_repository.dart';
import 'package:jgms_mobile/features/auth/presentation/screens/change_password_screen.dart';

void main() {
  testWidgets('change password form validates and submits credentials', (
    tester,
  ) async {
    final requests = <RequestOptions>[];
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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(AuthRepository(dio)),
        ],
        child: const MaterialApp(home: ChangePasswordScreen()),
      ),
    );

    await tester.tap(find.byKey(const Key('changePasswordButton')));
    await tester.pump();
    expect(find.text('Vui lòng nhập mật khẩu hiện tại.'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu mới.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('currentPasswordField')),
      'current-password',
    );
    await tester.enterText(
      find.byKey(const Key('newPasswordField')),
      'new-password',
    );
    await tester.enterText(
      find.byKey(const Key('confirmPasswordField')),
      'new-password',
    );
    await tester.tap(find.byKey(const Key('changePasswordButton')));
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(requests.single.path, '/auth/change-password');
    expect(requests.single.data, {
      'currentPassword': 'current-password',
      'newPassword': 'new-password',
    });
  });
}
