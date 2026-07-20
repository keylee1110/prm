import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/auth/data/auth_repository.dart';
import 'package:jgms_mobile/features/auth/presentation/screens/registration_screen.dart';

void main() {
  testWidgets('student registration form submits and closes after success',
      (tester) async {
    final requests = <RequestOptions>[];
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            AuthRepository(_recordingDio(requests)),
          ),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          home: const Scaffold(body: Text('Login placeholder')),
        ),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const RegistrationScreen()),
    );
    await tester.pumpAndSettle();

    Future<void> enterField(String key, String value) async {
      final finder = find.byKey(Key(key));
      await tester.scrollUntilVisible(
        finder,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(finder, value);
    }

    await enterField('registration_full_name', 'Student User');
    await enterField('registration_email', 'student@example.com');
    await enterField('registration_phone', '0901234567');
    await enterField('registration_student_code', 'SE123456');
    await enterField('registration_password', 'password123');
    await enterField('registration_confirm_password', 'password123');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Đăng ký'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng ký'));
    await tester.pumpAndSettle();

    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/auth/register');
    expect(request.data['studentCode'], 'SE123456');
    expect(find.text('Login placeholder'), findsOneWidget);
    expect(find.byType(RegistrationScreen), findsNothing);
  });

  testWidgets('lecturer selection hides student-only integration fields',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            AuthRepository(_recordingDio(<RequestOptions>[])),
          ),
        ],
        child: const MaterialApp(home: RegistrationScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lecturer'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('registration_student_code')), findsNothing);
    expect(find.byKey(const Key('registration_github')), findsNothing);
    expect(find.byKey(const Key('registration_jira')), findsNothing);
  });

  testWidgets('registration shows an inline error for an invalid phone',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            AuthRepository(_recordingDio(<RequestOptions>[])),
          ),
        ],
        child: const MaterialApp(home: RegistrationScreen()),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('registration_phone')),
      '12345',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Đăng ký'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng ký'));
    await tester.pump();

    expect(find.text('Số điện thoại không đúng định dạng'), findsOneWidget);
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
