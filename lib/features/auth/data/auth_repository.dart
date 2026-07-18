import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/security/secure_storage.dart';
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
    final response = await _dio.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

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
}
