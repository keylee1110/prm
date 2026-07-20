import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../../../core/network/dio_client.dart';
import '../../../data/models/json_map.dart';

final srsRepositoryProvider = Provider<SrsRepository>((ref) {
  return SrsRepository(ref.read(dioProvider));
});

class SrsRepository {
  SrsRepository(this._dio);

  final Dio _dio;

  Future<List<JsonMap>> getSrsDocuments(String groupCode) =>
      _getList('/students/groups/$groupCode/srs-documents');

  Future<List<JsonMap>> getMemberSrsDocuments(String groupCode) =>
      _getList('/students/my-srs-documents/$groupCode');

  Future<JsonMap> getSrsDocument(String groupCode, int documentId) =>
      _getMap('/students/groups/$groupCode/srs-documents/$documentId');

  Future<JsonMap> getMemberSrsDocument(int documentId) =>
      _getMap('/students/srs-documents/$documentId');

  Future<void> generateSrsDocument(String groupCode, JsonMap data) => _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/srs-documents/generate',
          data: data,
        ),
      );

  Future<JsonMap> generateSrsDocumentAi(String groupCode, JsonMap data) =>
      _postMap(
        '/students/groups/$groupCode/srs-documents/generate-ai',
        data,
      );

  Future<void> updateSrsDocument(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _request(
        () => _dio.put<void>(
          '/students/groups/$groupCode/srs-documents/$documentId',
          data: data,
        ),
      );

  Future<void> regenerateSrsDocument(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _request(
        () => _dio.post<void>(
          '/students/groups/$groupCode/srs-documents/$documentId/regenerate',
          data: data,
        ),
      );

  Future<String> downloadSrsHtml(String groupCode, int documentId) async {
    try {
      final response = await _dio.get<String>(
        '/students/groups/$groupCode/srs-documents/$documentId/download',
        options: Options(responseType: ResponseType.plain),
      );
      return response.data ?? '';
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<int>> downloadSrsDoc(String groupCode, int documentId) async {
    try {
      final response = await _dio.get<List<int>>(
        '/students/groups/$groupCode/srs-documents/$documentId/download/doc',
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data ?? const [];
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<int>> downloadMemberSrsDocument(int documentId) async {
    try {
      final response = await _dio.get<List<int>>(
        '/students/srs-documents/$documentId/download',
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

  Future<JsonMap> _postMap(String path, JsonMap data) async {
    try {
      final response = await _dio.post<JsonMap>(path, data: data);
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
