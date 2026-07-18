import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/core/network/auth_interceptor.dart';
import 'package:jgms_mobile/core/security/secure_storage.dart';
import 'package:jgms_mobile/features/auth/data/auth_repository.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('login stores access token and restores user from JWT claims', () async {
    final requests = <RequestOptions>[];
    final accessToken = _jwt({
      'sub': '42',
      'email': 'student@example.com',
      'fullName': 'Student User',
      'role': 'STUDENT',
    });
    final dio = _successfulDio(
      requests,
      responseData: <String, dynamic>{'accessToken': accessToken},
    );

    final user = await AuthRepository(dio).login(
      email: 'student@example.com',
      password: 'password123',
    );

    expect(requests.single.method, 'POST');
    expect(requests.single.path, '/auth/login');
    expect(requests.single.data, {
      'email': 'student@example.com',
      'password': 'password123',
    });
    expect(await SecureStorage.instance.getAccessToken(), accessToken);
    expect(user.id, '42');
    expect(user.fullName, 'Student User');
    expect(user.role, 'STUDENT');
  });

  test('auth interceptor injects the stored bearer token', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'stored-access-token',
    });
    late RequestOptions capturedRequest;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.interceptors.add(AuthInterceptor());
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;
          handler.resolve(
            Response<void>(requestOptions: options, statusCode: 200),
          );
        },
      ),
    );

    await dio.get<void>('/students/profile');

    expect(
      capturedRequest.headers['Authorization'],
      'Bearer stored-access-token',
    );
  });

  test('current user and logout use only the local access token', () async {
    final accessToken = _jwt({
      'sub': '7',
      'email': 'student@example.com',
      'fullName': 'Local Student',
      'role': 'STUDENT',
    });
    FlutterSecureStorage.setMockInitialValues({'access_token': accessToken});
    final requests = <RequestOptions>[];
    final repository = AuthRepository(
      _successfulDio(requests, responseData: <String, dynamic>{}),
    );

    final user = await repository.getCurrentUser();
    await repository.logout();

    expect(user.id, '7');
    expect(user.fullName, 'Local Student');
    expect(requests, isEmpty);
    expect(await SecureStorage.instance.getAccessToken(), isNull);
  });

  test('401 on an authenticated request clears the local session', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'expired-access-token',
    });
    var forcedLogout = false;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.interceptors.add(
      AuthInterceptor(onForceLogout: () => forcedLogout = true),
    );
    dio.httpClientAdapter = _UnauthorizedAdapter();

    await expectLater(
      dio.get<void>('/students/profile'),
      throwsA(isA<DioException>()),
    );

    expect(forcedLogout, isTrue);
    expect(await SecureStorage.instance.getAccessToken(), isNull);
  });
}

Dio _successfulDio(
  List<RequestOptions> requests, {
  required Object responseData,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: responseData,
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

class _UnauthorizedAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      '{"message":"Unauthorized"}',
      401,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
