import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/student/group/data/models/group_models.dart';
import 'package:jgms_mobile/features/student/group/presentation/providers/group_provider.dart';
import 'package:jgms_mobile/features/student/integration/presentation/providers/integration_provider.dart';
import 'package:jgms_mobile/features/student/kanban/presentation/screens/student_kanban_screen.dart';
import 'package:jgms_mobile/features/student/requirement/presentation/providers/requirement_provider.dart';
import 'package:jgms_mobile/features/student/task/presentation/providers/task_provider.dart';

void main() {
  const memberGroup = StudentGroup(
    groupId: 1,
    groupCode: 'SWP391',
    groupName: 'JGMS',
    isLeader: false,
    lecturerName: 'Lecturer',
    projectName: 'JGMS',
    members: [],
  );

  testWidgets('member can search Jira issues but cannot trigger sync', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myGroupProvider.overrideWith((ref) async => memberGroup),
          groupIssuesProvider('SWP391').overrideWith(
            (ref) async => [
              {
                'issueKey': 'SWP391-10',
                'summary': 'Mobile chatbot',
                'status': 'IN_PROGRESS',
                'priority': 'High',
                'issueType': 'Task',
              },
            ],
          ),
          issueSyncStatusProvider(
            'SWP391',
          ).overrideWith((ref) async => {'status': 'COMPLETED'}),
          groupRequirementsProvider('SWP391').overrideWith((ref) async => []),
          groupTasksProvider('SWP391').overrideWith((ref) async => []),
        ],
        child: const MaterialApp(home: Scaffold(body: StudentKanbanScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SWP391-10'), findsOneWidget);
    expect(find.text('Đồng bộ'), findsNothing);

    await tester.enterText(find.byType(TextField), 'không tồn tại');
    await tester.pump();
    expect(find.text('Không có issue phù hợp với bộ lọc.'), findsOneWidget);
  });
}
