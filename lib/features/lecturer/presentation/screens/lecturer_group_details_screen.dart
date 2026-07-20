import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/lecturer_models.dart';
import '../providers/lecturer_actions.dart';
import '../providers/lecturer_provider.dart';

class LecturerGroupDetailsScreen extends ConsumerWidget {
  const LecturerGroupDetailsScreen({required this.groupCode, super.key});

  final String groupCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contextState = ref.watch(lecturerGroupContextProvider(groupCode));
    final actionState = ref.watch(lecturerActionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Chi tiết $groupCode')),
      body: contextState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: FilledButton.icon(
            onPressed: () =>
                ref.invalidate(lecturerGroupContextProvider(groupCode)),
            icon: const Icon(Icons.refresh),
            label: const Text('Tải lại'),
          ),
        ),
        data: (data) => DefaultTabController(
          length: 3,
          child: Column(
            children: [
              if (actionState.isLoading) const LinearProgressIndicator(),
              _GroupSummary(
                data: data,
                actionsEnabled: !actionState.isLoading,
                onEdit: () => _editGroup(context, ref, data.group),
                onAddMembers: () => _addMembers(context, ref),
              ),
              const TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.group_outlined), text: 'Thành viên'),
                  Tab(icon: Icon(Icons.task_outlined), text: 'Công việc'),
                  Tab(icon: Icon(Icons.description_outlined), text: 'Yêu cầu'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _MembersList(
                      items: data.members,
                      actionsEnabled: !actionState.isLoading,
                      onRemove: (member) => _removeMember(context, ref, member),
                    ),
                    _TasksList(items: data.tasks),
                    _RequirementsList(items: data.requirements),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editGroup(
    BuildContext context,
    WidgetRef ref,
    LecturerGroup group,
  ) async {
    final formKey = GlobalKey<FormState>();
    var groupName = group.groupName;
    var leaderIdentifier = group.leaderId?.toString() ?? '';
    var status = const {'active', 'inactive'}.contains(group.status)
        ? group.status
        : 'active';

    final payload = await showDialog<JsonMap>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Chỉnh sửa nhóm'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: groupName,
                    decoration: const InputDecoration(labelText: 'Tên nhóm'),
                    onChanged: (value) => groupName = value,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Tên nhóm là bắt buộc'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: leaderIdentifier,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'User ID của leader',
                    ),
                    onChanged: (value) => leaderIdentifier = value,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Trạng thái'),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Text('Inactive'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => status = value);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(dialogContext, <String, dynamic>{
                  'groupName': groupName.trim(),
                  'leaderId': leaderIdentifier.trim().isEmpty
                      ? null
                      : leaderIdentifier.trim(),
                  'status': status,
                });
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
    if (payload == null || !context.mounted) return;

    final success = await ref
        .read(lecturerActionsProvider.notifier)
        .updateGroup(groupCode, payload);
    if (context.mounted) {
      _showResult(context, ref, success, 'Đã cập nhật nhóm.');
    }
  }

  Future<void> _addMembers(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    var rawIdentifiers = '';
    final identifiers = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Thêm thành viên'),
        content: Form(
          key: formKey,
          child: TextFormField(
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            onChanged: (value) => rawIdentifiers = value,
            decoration: const InputDecoration(
              labelText: 'Email hoặc user ID',
              helperText:
                  'Phân cách bằng dấu phẩy, dấu chấm phẩy hoặc xuống dòng.',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Nhập ít nhất một sinh viên'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final values = rawIdentifiers
                  .split(RegExp(r'[\s,;]+'))
                  .map((value) => value.trim())
                  .where((value) => value.isNotEmpty)
                  .toSet()
                  .toList(growable: false);
              Navigator.pop(dialogContext, values);
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
    if (identifiers == null || identifiers.isEmpty || !context.mounted) return;

    final success = await ref
        .read(lecturerActionsProvider.notifier)
        .addGroupMembers(groupCode, identifiers);
    if (context.mounted) {
      _showResult(context, ref, success, 'Đã cập nhật thành viên nhóm.');
    }
  }

  Future<void> _removeMember(
    BuildContext context,
    WidgetRef ref,
    LecturerMember member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa thành viên'),
        content: Text(
          'Xóa ${member.userName.isEmpty ? member.email : member.userName} '
          'khỏi nhóm $groupCode?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final identifier =
        member.email.isEmpty ? member.userId.toString() : member.email;
    final success = await ref
        .read(lecturerActionsProvider.notifier)
        .removeGroupMember(groupCode, identifier);
    if (context.mounted) {
      _showResult(context, ref, success, 'Đã xóa thành viên khỏi nhóm.');
    }
  }

  void _showResult(
    BuildContext context,
    WidgetRef ref,
    bool success,
    String successMessage,
  ) {
    final actionState = ref.read(lecturerActionsProvider);
    final message = success
        ? successMessage
        : actionState.error?.toString() ?? 'Không thể thực hiện thao tác.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _GroupSummary extends StatelessWidget {
  const _GroupSummary({
    required this.data,
    required this.actionsEnabled,
    required this.onEdit,
    required this.onAddMembers,
  });

  final LecturerGroupContext data;
  final bool actionsEnabled;
  final VoidCallback onEdit;
  final VoidCallback onAddMembers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data.group.projectName,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text('${data.members.length} thành viên')),
              Chip(label: Text('${data.tasks.length} công việc')),
              Chip(label: Text('${data.requirements.length} yêu cầu')),
              OutlinedButton.icon(
                onPressed: actionsEnabled ? onEdit : null,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Chỉnh sửa nhóm'),
              ),
              FilledButton.icon(
                onPressed: actionsEnabled ? onAddMembers : null,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Thêm thành viên'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MembersList extends StatelessWidget {
  const _MembersList({
    required this.items,
    required this.actionsEnabled,
    required this.onRemove,
  });

  final List<LecturerMember> items;
  final bool actionsEnabled;
  final ValueChanged<LecturerMember> onRemove;

  @override
  Widget build(BuildContext context) => _EmptyAwareList(
        isEmpty: items.isEmpty,
        emptyText: 'Chưa có thành viên.',
        itemCount: items.length,
        itemBuilder: (context, index) {
          final member = items[index];
          return ListTile(
            leading: CircleAvatar(
              child: Text(member.userName.isEmpty ? '?' : member.userName[0]),
            ),
            title: Text(member.userName),
            subtitle: Text(member.email),
            trailing: member.isLeader
                ? const Chip(label: Text('Leader'))
                : IconButton(
                    onPressed: actionsEnabled ? () => onRemove(member) : null,
                    tooltip: 'Xóa thành viên',
                    icon: const Icon(Icons.person_remove_outlined),
                  ),
          );
        },
      );
}

class _TasksList extends StatelessWidget {
  const _TasksList({required this.items});

  final List<LecturerTask> items;

  @override
  Widget build(BuildContext context) => _EmptyAwareList(
        isEmpty: items.isEmpty,
        emptyText: 'Chưa có công việc.',
        itemCount: items.length,
        itemBuilder: (context, index) {
          final task = items[index];
          return ListTile(
            leading: const Icon(Icons.task_outlined),
            title: Text(task.title),
            subtitle: Text(
              task.assignedToName.isEmpty
                  ? 'Chưa giao • ${task.status}'
                  : '${task.assignedToName} • ${task.status}',
            ),
            trailing:
                task.priority.isEmpty ? null : Chip(label: Text(task.priority)),
          );
        },
      );
}

class _RequirementsList extends StatelessWidget {
  const _RequirementsList({required this.items});

  final List<LecturerRequirement> items;

  @override
  Widget build(BuildContext context) => _EmptyAwareList(
        isEmpty: items.isEmpty,
        emptyText: 'Chưa có yêu cầu.',
        itemCount: items.length,
        itemBuilder: (context, index) {
          final requirement = items[index];
          return ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(requirement.title),
            subtitle: Text(requirement.requirementCode),
            trailing: requirement.jiraStatus.isEmpty
                ? null
                : Chip(label: Text(requirement.jiraStatus)),
          );
        },
      );
}

class _EmptyAwareList extends StatelessWidget {
  const _EmptyAwareList({
    required this.isEmpty,
    required this.emptyText,
    required this.itemCount,
    required this.itemBuilder,
  });

  final bool isEmpty;
  final String emptyText;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (isEmpty) return Center(child: Text(emptyText));
    return ListView.separated(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      separatorBuilder: (_, __) => const Divider(height: 1),
    );
  }
}
