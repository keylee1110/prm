import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/core/security/secure_storage.dart';
import 'package:jgms_mobile/features/auth/data/auth_repository.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('Jira SSO callback distinguishes a new user profile', () async {
    final requests = <RequestOptions>[];
    final repository = AuthRepository(
      _recordingDio(
        requests,
        responses: [
          <String, dynamic>{
            'isNewUser': true,
            'profile': {
              'email': 'student@example.com',
              'name': 'Student User',
              'jiraAccountId': 'jira-account',
            },
            'accessToken': 'jira-access',
            'refreshToken': 'jira-refresh',
            'expiresIn': 3600,
          },
        ],
      ),
    );

    final result = await repository.exchangeJiraSsoCode('oauth-code');

    expect(requests.single.path, '/auth/sso/jira/callback');
    expect(requests.single.data, {'code': 'oauth-code'});
    expect(result.isNewUser, isTrue);
    expect(result.profile.jiraAccountId, 'jira-account');
    expect(await SecureStorage.instance.getAccessToken(), isNull);
  });

  test('existing Jira SSO user stores the callback JWT', () async {
    final jwt = _jwt({
      'sub': '7',
      'email': 'existing@example.com',
      'fullName': 'Existing User',
      'role': 'STUDENT',
    });
    final repository = AuthRepository(
      _recordingDio(
        <RequestOptions>[],
        responses: [
          <String, dynamic>{
            'isNewUser': false,
            'accessToken': jwt,
          },
        ],
      ),
    );

    final callback = await repository.exchangeJiraSsoCode('oauth-code');
    final user = await repository.signInWithJiraSsoResult(callback);

    expect(callback.isNewUser, isFalse);
    expect(user.id, '7');
    expect(user.fullName, 'Existing User');
    expect(await SecureStorage.instance.getAccessToken(), jwt);
  });

  test('Jira SSO profile completion stores the returned JWT', () async {
    final jwt = _jwt({
      'sub': '42',
      'email': 'student@example.com',
      'fullName': 'Student User',
      'role': 'STUDENT',
    });
    final requests = <RequestOptions>[];
    final repository = AuthRepository(
      _recordingDio(
        requests,
        responses: [
          <String, dynamic>{
            'isNewUser': true,
            'profile': {
              'email': 'student@example.com',
              'name': 'Student User',
              'jiraAccountId': 'jira-account',
            },
            'accessToken': 'jira-access',
            'refreshToken': 'jira-refresh',
            'expiresIn': 3600,
          },
          <String, dynamic>{'accessToken': jwt},
        ],
      ),
    );

    final callback = await repository.exchangeJiraSsoCode('oauth-code');
    final user = await repository.registerJiraSsoUser(
      callback: callback,
      phone: '0901234567',
      studentCode: 'SE123456',
    );

    final request = requests[1];
    expect(request.path, '/auth/sso/jira/register');
    expect(request.data, {
      'email': 'student@example.com',
      'name': 'Student User',
      'jiraAccountId': 'jira-account',
      'phone': '0901234567',
      'studentCode': 'SE123456',
      'accessToken': 'jira-access',
      'refreshToken': 'jira-refresh',
      'expiresIn': 3600,
    });
    expect(user.role, 'STUDENT');
    expect(await SecureStorage.instance.getAccessToken(), jwt);
  });
}

Dio _recordingDio(
  List<RequestOptions> requests, {
  required List<Map<String, dynamic>> responses,
}) {
  var index = 0;
  final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(
          Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: responses[index++],
          ),
        );
      },
    ),
  );
  return dio;
}

String _jwt(Map<String, dynamic> claims) {
  String encode(Map<String, dynamic> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'none', 'typ': 'JWT'})}.${encode(claims)}.';
}
