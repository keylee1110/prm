import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../presentation/widgets/admin_resource_view.dart';
import '../providers/admin_project_provider.dart';

class AdminProjectsScreen extends ConsumerWidget {
  const AdminProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminResourceView(
        value: ref.watch(adminProjectsProvider),
        onRefresh: () => ref.refresh(adminProjectsProvider.future),
        emptyText: 'Chưa có dự án.',
        leading: (item) =>
            const CircleAvatar(child: Icon(Icons.folder_outlined)),
        title: (item) => adminText(item, 'projectName', fallback: 'Dự án'),
        subtitle: (item) =>
            '${adminText(item, 'groupCode', fallback: 'Chưa gán nhóm')} • '
            '${adminText(item, 'status')}',
      );
}
