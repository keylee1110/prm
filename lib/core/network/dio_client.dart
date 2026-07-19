import 'dart:io';
import 'package:flutter/foundation.dart';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
  final developmentBaseUrl = (kIsWeb)
      ? 'http://localhost:5284/api'
      : (Platform.isAndroid
          ? 'http://10.0.2.2:5284/api'
          : 'http://localhost:5284/api');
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
