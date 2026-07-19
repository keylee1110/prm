import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/screens/change_password_screen.dart';
import '../providers/lecturer_provider.dart';

class LecturerProfileScreen extends ConsumerWidget {
  const LecturerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(lecturerProfileProvider);
    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: FilledButton.icon(
          onPressed: () => ref.invalidate(lecturerProfileProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Tải lại'),
        ),
      ),
      data: (data) => RefreshIndicator(
        onRefresh: () => ref.refresh(lecturerProfileProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 38,
                      child: Text(
                        data.fullName.isEmpty
                            ? 'L'
                            : data.fullName[0].toUpperCase(),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      data.fullName.isEmpty ? 'Lecturer' : data.fullName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(data.role.isEmpty
                        ? 'LECTURER'
                        : data.role.toUpperCase()),
                    const Divider(height: 32),
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email'),
                      subtitle: Text(data.email),
                    ),
                    ListTile(
                      leading: const Icon(Icons.phone_outlined),
                      title: const Text('Số điện thoại'),
                      subtitle: Text(
                          data.phone.isEmpty ? 'Chưa cập nhật' : data.phone),
                    ),
                    ListTile(
                      leading: const Icon(Icons.verified_user_outlined),
                      title: const Text('Trạng thái'),
                      subtitle: Text(
                        data.status.isEmpty
                            ? 'ACTIVE'
                            : data.status.toUpperCase(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ChangePasswordScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.lock_reset),
                      label: const Text('Đổi mật khẩu'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
