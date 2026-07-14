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
    final accessToken = data['accessToken'] as String;
    final refreshToken = data['refreshToken']?.toString() ?? '';

    // Save tokens securely
    await SecureStorage.instance.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    final userJson = data['user'];
    if (userJson is Map<String, dynamic>) {
      return UserModel.fromJson(userJson);
    }

    return _userFromAccessToken(accessToken);
  }

  // Logout from server and clear local secure tokens
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {
      // Fail silently if server is unreachable, we still clear local session
    } finally {
      await SecureStorage.instance.clearTokens();
    }
  }

  // Verify and fetch user details with existing access token
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      final userJson = response.data as Map<String, dynamic>;
      return UserModel.fromJson(userJson);
    } on DioException {
      final accessToken = await SecureStorage.instance.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) rethrow;
      return _userFromAccessToken(accessToken);
    }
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
