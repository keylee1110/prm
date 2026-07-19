import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../presentation/widgets/admin_resource_view.dart';
import '../providers/admin_group_provider.dart';

class AdminGroupsScreen extends ConsumerWidget {
  const AdminGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminResourceView(
        value: ref.watch(adminGroupsProvider),
        onRefresh: () => ref.refresh(adminGroupsProvider.future),
        emptyText: 'Chưa có nhóm.',
        leading: (item) =>
            const CircleAvatar(child: Icon(Icons.groups_outlined)),
        title: (item) => adminText(item, 'groupCode', fallback: 'Nhóm'),
        subtitle: (item) =>
            '${adminText(item, 'projectName', fallback: 'Chưa có dự án')} • '
            '${adminText(item, 'memberCount', fallback: '0')} thành viên',
      );
}
