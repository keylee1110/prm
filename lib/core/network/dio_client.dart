import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
  final developmentBaseUrl = Platform.isAndroid
      ? 'http://10.0.2.2:5284/api'
      : 'http://localhost:5284/api';
  final dio = Dio(
    BaseOptions(
      baseUrl: configuredBaseUrl.isEmpty
          ? developmentBaseUrl
          : configuredBaseUrl.replaceFirst(RegExp(r'/$'), ''),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(AuthInterceptor(dio: dio));

  return dio;
});
