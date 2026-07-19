import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/network/dio_client.dart';

// Tạm thời vẫn dùng model cũ
import '../../../data/models/json_map.dart';
import '../models/dashboard_models.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.read(dioProvider));
});

class DashboardRepository {
  DashboardRepository(this._dio);

  final Dio _dio;
  Future<StudentDashboard> getDashboard({int? projectId}) async {
    try {
      final responses = await Future.wait([
        _dio.get<JsonMap>(
          '/students/statistics',
          queryParameters: {
            if (projectId != null) 'projectId': projectId,
          },
        ),
        _dio.get<JsonMap>('/students/statistics/tasks-by-status'),
        _dio.get<JsonMap>('/students/statistics/tasks'),
        _dio.get<JsonMap>('/students/statistics/commits'),
      ]);
      return StudentDashboard(
        overview: PersonalOverview.fromJson(_map(responses[0].data)),
        tasksByStatus: TaskStatusStats.fromJson(_map(responses[1].data)),
        taskStats: PersonalTaskStats.fromJson(_map(responses[2].data)),
        commitStats: CommitStats.fromJson(_map(responses[3].data)),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static JsonMap _map(dynamic data) =>
      data is JsonMap ? data : <String, dynamic>{};
}
