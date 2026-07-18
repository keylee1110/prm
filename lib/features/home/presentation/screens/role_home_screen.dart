import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'admin_home_screen.dart';
import 'lecturer_home_screen.dart';
import 'student_home_screen.dart';

class RoleHomeScreen extends StatelessWidget {
  const RoleHomeScreen({required this.user, super.key});

  final UserModel user;

  @override
  Widget build(BuildContext context) => switch (user.normalizedRole) {
        'STUDENT' => const StudentHomeScreen(),
        'LECTURER' => LecturerHomeScreen(user: user),
        'ADMIN' => AdminHomeScreen(user: user),
        _ => UnsupportedRoleScreen(role: user.normalizedRole),
      };
}

class UnsupportedRoleScreen extends ConsumerWidget {
  const UnsupportedRoleScreen({required this.role, super.key});

  final String role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('JGMS Mobile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.admin_panel_settings_outlined, size: 64),
              const SizedBox(height: 16),
              Text(
                'Vai trò ${role.isEmpty ? 'không xác định' : role} '
                'chưa được hỗ trợ trên mobile.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => ref.read(authStateProvider.notifier).logout(),
                icon: const Icon(Icons.logout),
                label: const Text('Đăng xuất'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
