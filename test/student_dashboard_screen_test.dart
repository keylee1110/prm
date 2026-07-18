import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/student/dashboard/data/models/dashboard_models.dart';
import 'package:jgms_mobile/features/student/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:jgms_mobile/features/student/dashboard/presentation/screens/student_dashboard_screen.dart';

void main() {
  testWidgets('dashboard renders API state from Riverpod', (tester) async {
    const dashboard = StudentDashboard(
      overview: PersonalOverview(
        totalTasks: 10,
        completedTasks: 5,
        inProgressTasks: 3,
        overdueTasks: 1,
        completionRate: 50,
        totalCommits: 12,
      ),
      tasksByStatus: TaskStatusStats(
        todoTasks: 2,
        inProgressTasks: 3,
        doneTasks: 5,
        totalTasks: 10,
      ),
      taskStats: PersonalTaskStats(
        tasksAssigned: 10,
        tasksCompleted: 5,
        tasksPending: 5,
        completionPercentage: 50,
      ),
      commitStats: CommitStats(
        totalCommits: 12,
        commitsThisWeek: 3,
        commitsThisMonth: 8,
        averageCommitsPerDay: 1.5,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studentDashboardProvider.overrideWith((ref) async => dashboard),
        ],
        child: const MaterialApp(
          home: Scaffold(body: StudentDashboardScreen()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Tổng quan'), findsOneWidget);
    expect(find.text('Tỷ lệ hoàn thành'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Hoạt động commit'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Hoạt động commit'), findsOneWidget);
  });
}
