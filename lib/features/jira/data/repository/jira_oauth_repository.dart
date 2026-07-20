import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/jira_oauth_models.dart';

final jiraOAuthRepositoryProvider = Provider<JiraOAuthRepository>((ref) {
  return JiraOAuthRepository(ref.read(dioProvider));
});

class JiraOAuthRepository {
  JiraOAuthRepository(this._dio);

  final Dio _dio;

  Uri authorizationUri({required String state}) {
    final baseUri = Uri.parse(_dio.options.baseUrl);
    final basePath = baseUri.path.replaceFirst(RegExp(r'/$'), '');
    return baseUri.replace(
      path: '$basePath/jira/auth/login',
      queryParameters: {'state': state},
    );
  }

  Future<JiraOAuthTokens> exchangeCode(String code) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/jira/auth/callback',
        data: jsonEncode(code),
        options: Options(contentType: Headers.jsonContentType),
      );
      return JiraOAuthTokens.fromJson(_map(response.data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static Map<String, dynamic> _map(dynamic data) =>
      data is Map<String, dynamic> ? data : <String, dynamic>{};
}
