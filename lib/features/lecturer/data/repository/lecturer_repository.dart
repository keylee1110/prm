import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/lecturer_models.dart';

final lecturerRepositoryProvider = Provider<LecturerRepository>((ref) {
  return LecturerRepository(ref.read(dioProvider));
});

class LecturerRepository {
  LecturerRepository(this._dio);

  final Dio _dio;

  Future<LecturerProfile> getProfile() => _getMap(
        '/lecturers/profile',
        LecturerProfile.fromJson,
      );

  Future<List<LecturerGroup>> getGroups() => _getList(
        '/lecturers/groups',
        LecturerGroup.fromJson,
      );

  Future<LecturerGroup> getGroup(String groupCode) => _getMap(
        '/lecturers/groups/${Uri.encodeComponent(groupCode)}',
        LecturerGroup.fromJson,
      );

  Future<List<LecturerMember>> getGroupMembers(String groupCode) => _getList(
        '/lecturers/groups/${Uri.encodeComponent(groupCode)}/members',
        LecturerMember.fromJson,
      );

  Future<List<LecturerRequirement>> getGroupRequirements(String groupCode) =>
      _getList(
        '/lecturers/groups/${Uri.encodeComponent(groupCode)}/requirements',
        LecturerRequirement.fromJson,
      );

  Future<List<LecturerTask>> getGroupTasks(String groupCode) => _getList(
        '/lecturers/groups/${Uri.encodeComponent(groupCode)}/tasks',
        LecturerTask.fromJson,
      );

  Future<List<LecturerProgressReport>> getProgressReports(String groupCode) =>
      _getList(
        '/lecturers/groups/${Uri.encodeComponent(groupCode)}/progress-reports',
        LecturerProgressReport.fromJson,
      );

  Future<List<int>> exportProgressReport(
    String groupCode,
    int reportId,
    String format,
  ) async {
    try {
      final response = await _dio.get<List<int>>(
        '/lecturers/groups/${Uri.encodeComponent(groupCode)}'
        '/progress-reports/$reportId/export',
        queryParameters: {'format': format},
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? const [];
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<LecturerCommitStatistics> getCommitStatistics(String groupCode) =>
      _getMap(
        '/lecturers/groups/${Uri.encodeComponent(groupCode)}'
        '/commit-statistics',
        LecturerCommitStatistics.fromJson,
      );

  Future<T> _getMap<T>(String path, T Function(JsonMap) fromJson) async {
    try {
      final response = await _dio.get<JsonMap>(path);
      return fromJson(_map(response.data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<T>> _getList<T>(
    String path,
    T Function(JsonMap) fromJson,
  ) async {
    try {
      final response = await _dio.get<List<dynamic>>(path);
      return (response.data ?? const [])
          .whereType<JsonMap>()
          .map(fromJson)
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static JsonMap _map(dynamic data) =>
      data is JsonMap ? data : <String, dynamic>{};
}
