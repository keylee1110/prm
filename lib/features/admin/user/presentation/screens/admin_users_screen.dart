import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../presentation/widgets/admin_resource_view.dart';
import '../providers/admin_user_provider.dart';

class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminResourceView(
        value: ref.watch(adminUsersProvider),
        onRefresh: () => ref.refresh(adminUsersProvider.future),
        emptyText: 'Chưa có người dùng.',
        leading: (item) =>
            const CircleAvatar(child: Icon(Icons.person_outline)),
        title: (item) => adminText(item, 'fullName', fallback: 'Người dùng'),
        subtitle: (item) =>
            '${adminText(item, 'email')} • ${adminText(item, 'role')}',
      );
}
