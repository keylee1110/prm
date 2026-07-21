import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/auth/data/auth_repository.dart';
import 'package:jgms_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:jgms_mobile/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('login remains visible and reports invalid credentials',
      (tester) async {
    final responseGate = Completer<void>();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          await responseGate.future;
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 401,
                data: const {'message': 'Invalid email or password'},
              ),
              type: DioExceptionType.badResponse,
            ),
          );
        },
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(AuthRepository(dio)),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'missing@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pump();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    responseGate.complete();
    await tester.pumpAndSettle();

    expect(
      find.text('Sai tài khoản hoặc mật khẩu. Vui lòng thử lại.'),
      findsOneWidget,
    );
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
