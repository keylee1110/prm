import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';
import '../models/group_models.dart';

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return GroupRepository(ref.read(dioProvider));
});

class GroupRepository {
  GroupRepository(this._dio);

  final Dio _dio;

  Future<StudentGroup?> getMyGroup() async {
    try {
      final response = await _dio.get<JsonMap>('/students/my-group');
      return StudentGroup.fromJson(_map(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw ApiException.fromDio(error);
    }
  }

  Future<JsonMap> getGroupProject(String groupCode) async {
    try {
      final response = await _dio.get<JsonMap>(
        '/students/groups/$groupCode/project',
      );
      return _map(response.data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static JsonMap _map(dynamic data) =>
      data is JsonMap ? data : <String, dynamic>{};
}
