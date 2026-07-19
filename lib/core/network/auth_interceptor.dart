import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../security/secure_storage.dart';

class AuthInterceptor extends QueuedInterceptor {
  VoidCallback? onForceLogout;

  AuthInterceptor({this.onForceLogout});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add Access Token to Header
    final accessToken = await SecureStorage.instance.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final hadBearerToken =
        err.requestOptions.headers['Authorization']?.toString().isNotEmpty ==
            true;
    if (err.response?.statusCode == 401 && hadBearerToken) {
      await SecureStorage.instance.clearTokens();
      onForceLogout?.call();
    }

    return handler.next(err);
  }
}
