import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException error) {
    final data = error.response?.data;
    final serverMessage = data is Map<String, dynamic>
        ? data['user_message'] ?? data['message'] ?? data['title']
        : null;

    return ApiException(
      serverMessage?.toString() ?? _fallbackMessage(error.type),
      statusCode: error.response?.statusCode,
    );
  }

  static String _fallbackMessage(DioExceptionType type) => switch (type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          'Kết nối quá thời gian. Vui lòng thử lại.',
        DioExceptionType.connectionError => 'Không thể kết nối đến máy chủ.',
        _ => 'Đã xảy ra lỗi. Vui lòng thử lại.',
      };

  @override
  String toString() => message;
}
