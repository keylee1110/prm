import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/lecturer/data/models/lecturer_models.dart';
import 'package:jgms_mobile/features/lecturer/data/repository/lecturer_repository.dart';
import 'package:jgms_mobile/features/lecturer/presentation/providers/lecturer_provider.dart';
import 'package:jgms_mobile/features/lecturer/presentation/screens/lecturer_group_details_screen.dart';

void main() {
  testWidgets('lecturer can add members from group details', (tester) async {
    final requests = <RequestOptions>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lecturerRepositoryProvider.overrideWithValue(
            LecturerRepository(_recordingDio(requests)),
          ),
          lecturerGroupContextProvider.overrideWith(
            (ref, groupCode) async => _groupContext,
          ),
        ],
        child: const MaterialApp(
          home: LecturerGroupDetailsScreen(groupCode: 'SE1234'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm thành viên'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'student@example.com, 10',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Thêm'));
    await tester.pumpAndSettle();

    final mutationRequests = requests
        .where(
          (request) =>
              request.method == 'POST' &&
              request.path == '/lecturers/groups/SE1234/members',
        )
        .toList(growable: false);
    expect(mutationRequests, hasLength(1));
    final request = mutationRequests.single;
    expect(request.method, 'POST');
    expect(request.path, '/lecturers/groups/SE1234/members');
    expect(request.data, {
      'studentIdentifiers': ['student@example.com', '10'],
    });
    expect(find.text('Đã cập nhật thành viên nhóm.'), findsOneWidget);
  });
}

const _groupContext = LecturerGroupContext(
  group: LecturerGroup(
    groupId: 1,
    groupCode: 'SE1234',
    groupName: 'Group 1',
    lecturerName: 'Lecturer',
    leaderName: 'Leader',
    projectName: 'JGMS',
    status: 'active',
    memberCount: 0,
    members: [],
  ),
  members: [],
  tasks: [],
  requirements: [],
);

Dio _recordingDio(List<RequestOptions> requests) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(
          Response<void>(requestOptions: options, statusCode: 200),
        );
      },
    ),
  );
  return dio;
}
