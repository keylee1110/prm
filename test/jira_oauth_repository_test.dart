import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/jira/data/repository/jira_oauth_repository.dart';

void main() {
  test('builds the Jira authorization endpoint from the configured API URL',
      () {
    final repository = JiraOAuthRepository(
      Dio(BaseOptions(baseUrl: 'https://api.example.test/api')),
    );

    final uri = repository.authorizationUri(state: 'sso');

    expect(uri.path, '/api/jira/auth/login');
    expect(uri.queryParameters, {'state': 'sso'});
  });

  test('exchanges a Jira code as a JSON string primitive', () async {
    late RequestOptions request;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            request = options;
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: const {
                  'cloudId': 'cloud-1',
                  'accessToken': 'jira-access',
                  'refreshToken': 'jira-refresh',
                  'expiresIn': 3600,
                },
              ),
            );
          },
        ),
      );

    final tokens = await JiraOAuthRepository(dio).exchangeCode('oauth-code');

    expect(request.method, 'POST');
    expect(request.path, '/jira/auth/callback');
    expect(request.data, jsonEncode('oauth-code'));
    expect(request.contentType, Headers.jsonContentType);
    expect(tokens.cloudId, 'cloud-1');
    expect(tokens.expiresIn, 3600);
  });
}
