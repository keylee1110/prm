import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';
import '../models/student_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.read(dioProvider));
});

class ProfileRepository {
  ProfileRepository(this._dio);

  final Dio _dio;

  Future<StudentProfile> getProfile() async {
    try {
      final response = await _dio.get<JsonMap>('/students/profile');
      return StudentProfile.fromJson(_map(response.data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<StudentProfile> updateProfile({
    required String phone,
    required String githubUsername,
    required String jiraAccountId,
  }) async {
    try {
      final response = await _dio.put<JsonMap>(
        '/students/profile',
        data: {
          'phone': phone.trim().isEmpty ? null : phone.trim(),
          'githubUsername':
              githubUsername.trim().isEmpty ? null : githubUsername.trim(),
          'jiraAccountId':
              jiraAccountId.trim().isEmpty ? null : jiraAccountId.trim(),
        },
      );

      return StudentProfile.fromJson(_map(response.data));
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static JsonMap _map(dynamic data) =>
      data is JsonMap ? data : <String, dynamic>{};
}
