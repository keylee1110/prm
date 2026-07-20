import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/admin/data/repository/admin_api_client.dart';
import 'package:jgms_mobile/features/admin/group/data/repository/admin_group_repository.dart';
import 'package:jgms_mobile/features/admin/group/presentation/providers/admin_group_provider.dart';
import 'package:jgms_mobile/features/admin/group/presentation/screens/admin_groups_screen.dart';
import 'package:jgms_mobile/features/admin/project/data/repository/admin_project_repository.dart';
import 'package:jgms_mobile/features/admin/project/presentation/providers/admin_project_provider.dart';
import 'package:jgms_mobile/features/admin/project/presentation/screens/admin_projects_screen.dart';

void main() {
  testWidgets('admin confirms before clearing every group member',
      (tester) async {
    final requests = <RequestOptions>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminGroupsProvider.overrideWith(
            (_) async => [
              {'groupCode': 'SE1', 'memberCount': 4, 'projectName': 'JGMS'},
            ],
          ),
          adminGroupRepositoryProvider.overrideWithValue(
            AdminGroupRepository(AdminApiClient(_dio(requests))),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: AdminGroupsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Thao tác nhóm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa toàn bộ thành viên'));
    await tester.pumpAndSettle();

    expect(find.text('Xóa toàn bộ thành viên?'), findsOneWidget);
    expect(find.textContaining('project đã hoàn thành'), findsOneWidget);

    await tester.tap(find.text('Xóa thành viên'));
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(requests.single.method, 'DELETE');
    expect(requests.single.path, '/admin/groups/SE1/members');
    expect(
      find.text('Đã xóa toàn bộ thành viên của nhóm SE1.'),
      findsOneWidget,
    );
  });

  testWidgets('admin updates GitHub without replacing an omitted token',
      (tester) async {
    final requests = <RequestOptions>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminProjectsProvider.overrideWith(
            (_) async => [
              {
                'groupCode': 'SE1',
                'projectName': 'JGMS',
                'status': 'active',
                'repoOwner': 'old-owner',
                'repoName': 'old-repo',
              },
            ],
          ),
          adminProjectRepositoryProvider.overrideWithValue(
            AdminProjectRepository(AdminApiClient(_dio(requests))),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: AdminProjectsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Thao tác project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cập nhật GitHub'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'new-owner');
    await tester.enterText(fields.at(1), 'new-repo');
    await tester.tap(find.widgetWithText(FilledButton, 'Cập nhật'));
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(requests.single.method, 'PUT');
    expect(
      requests.single.path,
      '/admin/groups/SE1/project/integrations/github',
    );
    expect(requests.single.data, {
      'repoOwner': 'new-owner',
      'repoName': 'new-repo',
      'repoUrl': '',
    });
    expect(find.text('Đã cập nhật GitHub cho nhóm SE1.'), findsOneWidget);
  });

  testWidgets('admin confirms before deleting a project', (tester) async {
    final requests = <RequestOptions>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminProjectsProvider.overrideWith(
            (_) async => [
              {
                'groupCode': 'SE1',
                'projectName': 'JGMS',
                'status': 'completed',
              },
            ],
          ),
          adminProjectRepositoryProvider.overrideWithValue(
            AdminProjectRepository(AdminApiClient(_dio(requests))),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: AdminProjectsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Thao tác project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa project'));
    await tester.pumpAndSettle();

    expect(find.text('Xóa project?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa project'));
    await tester.pumpAndSettle();

    expect(requests, hasLength(1));
    expect(requests.single.method, 'DELETE');
    expect(requests.single.path, '/admin/groups/SE1/project');
    expect(find.text('Đã xóa project của nhóm SE1.'), findsOneWidget);
  });
}

Dio _dio(List<RequestOptions> requests) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler
            .resolve(Response<void>(requestOptions: options, statusCode: 200));
      },
    ),
  );
  return dio;
}
