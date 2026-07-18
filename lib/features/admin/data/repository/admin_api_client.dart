import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../models/json_map.dart';

class AdminApiClient {
  AdminApiClient(this.dio);

  final Dio dio;

  Future<List<JsonMap>> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dio.get<List<dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return (response.data ?? const [])
          .whereType<JsonMap>()
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<JsonMap> getMap(String path) async {
    try {
      final response = await dio.get<JsonMap>(path);
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> request(
    String method,
    String path, {
    JsonMap? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      await dio.request<void>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(method: method),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
