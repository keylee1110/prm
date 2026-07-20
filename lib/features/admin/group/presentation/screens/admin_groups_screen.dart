import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../presentation/widgets/admin_resource_view.dart';
import '../providers/admin_group_actions.dart';
import '../providers/admin_group_provider.dart';

class AdminGroupsScreen extends ConsumerWidget {
  const AdminGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final action = ref.watch(adminGroupActionsProvider);
    return AdminResourceView(
      value: ref.watch(adminGroupsProvider),
      onRefresh: () => ref.refresh(adminGroupsProvider.future),
      emptyText: 'Chưa có nhóm.',
      leading: (item) => const CircleAvatar(child: Icon(Icons.groups_outlined)),
      title: (item) => adminText(item, 'groupCode', fallback: 'Nhóm'),
      subtitle: (item) =>
          '${adminText(item, 'projectName', fallback: 'Chưa có dự án')} • '
          '${adminText(item, 'memberCount', fallback: '0')} thành viên',
      trailing: (item) {
        final groupCode = adminText(item, 'groupCode');
        return PopupMenuButton<_GroupAction>(
          tooltip: 'Thao tác nhóm',
          enabled: groupCode.isNotEmpty && !action.isLoading,
          onSelected: (_) => _confirmClearMembers(context, ref, groupCode),
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: _GroupAction.clearMembers,
              child: Text('Xóa toàn bộ thành viên'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmClearMembers(
    BuildContext context,
    WidgetRef ref,
    String groupCode,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa toàn bộ thành viên?'),
        content: Text(
          'Nhóm $groupCode sẽ không còn thành viên. '
          'Thao tác này chỉ được server cho phép khi project đã hoàn thành.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa thành viên'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final success = await ref
        .read(adminGroupActionsProvider.notifier)
        .clearMembers(groupCode);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Đã xóa toàn bộ thành viên của nhóm $groupCode.'
              : 'Không thể xóa thành viên. Hãy kiểm tra trạng thái project.',
        ),
      ),
    );
  }
}

enum _GroupAction { clearMembers }
