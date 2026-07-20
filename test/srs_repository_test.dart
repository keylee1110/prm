import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/student/srs/data/repository/srs_repository.dart';

void main() {
  test('loads member-visible SRS documents by group code', () async {
    final requests = <RequestOptions>[];
    final repository = SrsRepository(
      _recordingDio(requests, responseData: <dynamic>[]),
    );

    await repository.getMemberSrsDocuments('SE1234');

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/students/my-srs-documents/SE1234');
  });

  test('loads a member-visible SRS document by document ID', () async {
    final requests = <RequestOptions>[];
    final repository = SrsRepository(
      _recordingDio(
        requests,
        responseData: <String, dynamic>{'documentId': 7},
      ),
    );

    final document = await repository.getMemberSrsDocument(7);

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/students/srs-documents/7');
    expect(document['documentId'], 7);
  });

  test('downloads member-visible SRS content as bytes', () async {
    final requests = <RequestOptions>[];
    final repository = SrsRepository(
      _recordingDio(requests, responseData: <int>[1, 2, 3]),
    );

    final bytes = await repository.downloadMemberSrsDocument(7);

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.path, '/students/srs-documents/7/download');
    expect(request.responseType, ResponseType.bytes);
    expect(bytes, <int>[1, 2, 3]);
  });
}

Dio _recordingDio(
  List<RequestOptions> requests, {
  Object? responseData,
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
