import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';

final requirementRepositoryProvider = Provider<RequirementRepository>((ref) {
  return RequirementRepository(ref.read(dioProvider));
});

class RequirementRepository {
  RequirementRepository(this._dio);

  final Dio _dio;

  Future<List<JsonMap>> getGroupRequirements(String groupCode) =>
      _getList('/students/groups/$groupCode/requirements');

  Future<void> createRequirement(String groupCode, JsonMap data) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/requirements',
          data: data,
        ),
      );

  Future<void> updateRequirement(
    String groupCode,
    int requirementId,
    JsonMap data,
  ) =>
      _request(
        () => _dio.put<void>(
          '/students/groups/$groupCode/requirements/$requirementId',
          data: data,
        ),
      );

  Future<void> deleteRequirement(String groupCode, int requirementId) =>
      _request(
        () => _dio.delete<void>(
          '/students/groups/$groupCode/requirements/$requirementId',
        ),
      );

  Future<void> importRequirements(String groupCode) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/requirements/import-from-jira',
        ),
      );

  Future<List<JsonMap>> reorderRequirements(
    String groupCode,
    List<JsonMap> items,
  ) async {
    try {
      final response = await _dio.put<List<dynamic>>(
        '/students/groups/$groupCode/requirements/reorder',
        data: {'items': items},
      );
      return (response.data ?? const [])
          .whereType<JsonMap>()
          .toList(growable: false);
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

  Future<void> _request(Future<Response<void>> Function() request) async {
    try {
      await request();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
