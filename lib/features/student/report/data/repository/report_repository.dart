import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(ref.read(dioProvider));
});

class ReportRepository {
  ReportRepository(this._dio);

  final Dio _dio;

  Future<List<JsonMap>> getProgressReports(String groupCode) =>
      _getList('/students/groups/$groupCode/progress-reports');

  Future<JsonMap> getProgressReportTemplate(String groupCode) =>
      _getMap('/students/groups/$groupCode/progress-reports/template');

  Future<void> createProgressReport(String groupCode, JsonMap data) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/progress-reports',
          data: data,
        ),
      );

  Future<String> previewProgressReport(
    String groupCode,
    int reportId,
  ) async {
    try {
      final response = await _dio.get<String>(
        '/students/groups/$groupCode/progress-reports/$reportId/preview',
      );
      return response.data ?? '';
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<int>> exportProgressReport(
    String groupCode,
    int reportId,
    String format,
  ) async {
    try {
      final response = await _dio.get<List<int>>(
        '/students/groups/$groupCode/progress-reports/$reportId/export',
        queryParameters: {'format': format},
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? const [];
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<JsonMap>> _getList(String path) async {
    try {
      final response = await _dio.get<List<dynamic>>(path);
      return (response.data ?? const [])
          .whereType<JsonMap>()
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<JsonMap> _getMap(String path) async {
    try {
      final response = await _dio.get<JsonMap>(path);
      return _map(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> _request(Future<Response<void>> Function() request) async {
    try {
      await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static JsonMap _map(dynamic data) =>
      data is JsonMap ? data : <String, dynamic>{};
}
