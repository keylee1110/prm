import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/lecturer/data/models/lecturer_models.dart';
import 'package:jgms_mobile/features/lecturer/presentation/providers/lecturer_provider.dart';
import 'package:jgms_mobile/features/lecturer/presentation/screens/lecturer_dashboard_screen.dart';

void main() {
  testWidgets('lecturer dashboard renders assigned groups', (tester) async {
    const group = LecturerGroup(
      groupId: 1,
      groupCode: 'SE1234',
      groupName: 'Group 1',
      lecturerName: 'Lecturer',
      leaderName: 'Leader',
      projectId: 10,
      projectName: 'JGMS',
      status: 'active',
      memberCount: 4,
      members: [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lecturerGroupsProvider.overrideWith((ref) async => [group]),
        ],
        child: const MaterialApp(
          home: Scaffold(body: LecturerDashboardScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nhóm đang hướng dẫn'), findsOneWidget);
    expect(find.text('SE1234'), findsOneWidget);
    expect(find.text('JGMS'), findsOneWidget);
    expect(find.text('4 thành viên'), findsOneWidget);
  });
}
