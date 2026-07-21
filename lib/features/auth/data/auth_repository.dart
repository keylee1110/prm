import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/security/secure_storage.dart';
import 'models/jira_sso_models.dart';
import 'models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(dioProvider));
});

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  // Email/Password login
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    late final Response<dynamic> response;
    try {
      response = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }

    final data = response.data as Map<String, dynamic>;
    final accessToken = data['accessToken']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      throw const FormatException(
          'Login response does not contain accessToken.');
    }

    await SecureStorage.instance.saveAccessToken(accessToken);

    final userJson = data['user'];
    if (userJson is Map<String, dynamic>) {
      return UserModel.fromJson(userJson);
    }

    return _userFromAccessToken(accessToken);
  }

  Future<void> logout() async {
    await SecureStorage.instance.clearTokens();
  }

  Future<UserModel> getCurrentUser() async {
    final accessToken = await SecureStorage.instance.getAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      throw StateError('No access token is stored.');
    }
    return _userFromAccessToken(accessToken);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _dio.put<void>(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<void> registerStudent({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    String? studentCode,
    String? githubUsername,
    String? jiraAccountId,
  }) async {
    try {
      await _dio.post<void>(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'fullName': fullName,
          'phone': phone,
          'studentCode': _nullableText(studentCode),
          'githubUsername': _nullableText(githubUsername),
          'jiraAccountId': _nullableText(jiraAccountId),
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> registerLecturer({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    try {
      await _dio.post<void>(
        '/auth/register/lecturer',
        data: {
          'email': email,
          'password': password,
          'fullName': fullName,
          'phone': phone,
        },
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<JiraSsoCallbackResult> exchangeJiraSsoCode(String code) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/sso/jira/callback',
      data: {'code': code},
    );
    return JiraSsoCallbackResult.fromJson(
      response.data ?? const <String, dynamic>{},
    );
  }

  Future<UserModel> signInWithJiraSsoResult(
    JiraSsoCallbackResult result,
  ) async {
    if (result.isNewUser || result.accessToken.isEmpty) {
      throw const FormatException(
        'Jira SSO result does not contain an existing-user access token.',
      );
    }
    await SecureStorage.instance.saveAccessToken(result.accessToken);
    return _userFromAccessToken(result.accessToken);
  }

  Future<UserModel> registerJiraSsoUser({
    required JiraSsoCallbackResult callback,
    required String phone,
    required String studentCode,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/sso/jira/register',
      data: {
        'email': callback.profile.email,
        'name': callback.profile.name,
        'jiraAccountId': callback.profile.jiraAccountId,
        'phone': phone,
        'studentCode': studentCode,
        'accessToken': callback.accessToken,
        'refreshToken': callback.refreshToken,
        'expiresIn': callback.expiresIn,
      },
    );
    final accessToken = response.data?['accessToken']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      throw const FormatException(
        'Jira SSO registration response does not contain accessToken.',
      );
    }
    await SecureStorage.instance.saveAccessToken(accessToken);
    return _userFromAccessToken(accessToken);
  }

  UserModel _userFromAccessToken(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      throw const FormatException('Access token is not a valid JWT.');
    }
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final claims = jsonDecode(payload) as Map<String, dynamic>;
    const nameClaim =
        'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name';
    const roleClaim =
        'http://schemas.microsoft.com/ws/2008/06/identity/claims/role';
    return UserModel.fromJson({
      ...claims,
      'id': claims['sub'] ?? claims['nameid'],
      'email': claims['email'] ?? '',
      'fullName': claims[nameClaim] ??
          claims['fullName'] ??
          claims['name'] ??
          claims['given_name'] ??
          '',
      'role': claims[roleClaim] ?? claims['role'],
    });
  }

  static String? _nullableText(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
