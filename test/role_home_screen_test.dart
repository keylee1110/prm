import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/admin/dashboard/presentation/providers/admin_dashboard_provider.dart';
import 'package:jgms_mobile/features/admin/group/presentation/providers/admin_group_provider.dart';
import 'package:jgms_mobile/features/admin/integration/presentation/providers/admin_integration_provider.dart';
import 'package:jgms_mobile/features/admin/project/presentation/providers/admin_project_provider.dart';
import 'package:jgms_mobile/features/admin/user/presentation/providers/admin_user_provider.dart';
import 'package:jgms_mobile/features/auth/data/models/user_model.dart';
import 'package:jgms_mobile/features/home/presentation/screens/admin_home_screen.dart';
import 'package:jgms_mobile/features/home/presentation/screens/lecturer_home_screen.dart';
import 'package:jgms_mobile/features/home/presentation/screens/role_home_screen.dart';
import 'package:jgms_mobile/features/lecturer/data/models/lecturer_models.dart';
import 'package:jgms_mobile/features/lecturer/presentation/providers/lecturer_provider.dart';

void main() {
  testWidgets('lowercase lecturer role opens lecturer shell', (tester) async {
    final user = UserModel(
      id: '5',
      email: 'lecturer@example.com',
      fullName: 'Lecturer User',
      role: ' lecturer ',
    );
    const profile = LecturerProfile(
      userId: 5,
      email: 'lecturer@example.com',
      fullName: 'Lecturer User',
      role: 'lecturer',
      phone: '',
      status: 'active',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lecturerGroupsProvider.overrideWith((ref) async => []),
          lecturerProfileProvider.overrideWith((ref) async => profile),
        ],
        child: MaterialApp(home: RoleHomeScreen(user: user)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LecturerHomeScreen), findsOneWidget);
    expect(find.text('Nhóm hướng dẫn'), findsWidgets);
    expect(find.text('Bạn chưa được phân công hướng dẫn nhóm nào.'),
        findsOneWidget);
  });

  testWidgets('admin role opens admin shell', (tester) async {
    final user = UserModel(
      id: '1',
      email: 'admin@example.com',
      fullName: 'Admin User',
      role: 'ADMIN',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminOverviewProvider.overrideWith(
            (ref) async =>
                const AdminOverview(users: 2, groups: 3, projects: 4),
          ),
          adminUsersProvider.overrideWith((ref) async => []),
          adminGroupsProvider.overrideWith((ref) async => []),
          adminProjectsProvider.overrideWith((ref) async => []),
          adminIntegrationsProvider.overrideWith((ref) async => []),
        ],
        child: MaterialApp(home: RoleHomeScreen(user: user)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AdminHomeScreen), findsOneWidget);
    expect(find.text('Tổng quan hệ thống'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('unsupported role does not fall through to a role shell', (
    tester,
  ) async {
    final user = UserModel(
      id: '1',
      email: 'manager@example.com',
      fullName: 'Manager User',
      role: 'MANAGER',
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: RoleHomeScreen(user: user)),
      ),
    );

    expect(find.byType(UnsupportedRoleScreen), findsOneWidget);
    expect(find.textContaining('MANAGER'), findsOneWidget);
  });
}
