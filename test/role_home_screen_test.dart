import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jgms_mobile/features/auth/data/models/user_model.dart';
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

  testWidgets('unsupported role does not fall through to student shell', (
    tester,
  ) async {
    final user = UserModel(
      id: '1',
      email: 'admin@example.com',
      fullName: 'Admin User',
      role: 'ADMIN',
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: RoleHomeScreen(user: user)),
      ),
    );

    expect(find.byType(UnsupportedRoleScreen), findsOneWidget);
    expect(find.textContaining('ADMIN'), findsOneWidget);
  });
}
