import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../presentation/widgets/admin_resource_view.dart';
import '../providers/admin_project_actions.dart';
import '../providers/admin_project_provider.dart';

class AdminProjectsScreen extends ConsumerWidget {
  const AdminProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final action = ref.watch(adminProjectActionsProvider);
    return AdminResourceView(
      value: ref.watch(adminProjectsProvider),
      onRefresh: () => ref.refresh(adminProjectsProvider.future),
      emptyText: 'Chưa có dự án.',
      leading: (item) => const CircleAvatar(child: Icon(Icons.folder_outlined)),
      title: (item) => adminText(item, 'projectName', fallback: 'Dự án'),
      subtitle: (item) =>
          '${adminText(item, 'groupCode', fallback: 'Chưa gán nhóm')} • '
          '${adminText(item, 'status')}',
      trailing: (item) {
        final groupCode = adminText(item, 'groupCode');
        return PopupMenuButton<_ProjectAction>(
          tooltip: 'Thao tác project',
          enabled: groupCode.isNotEmpty && !action.isLoading,
          onSelected: (selected) => _handleAction(
            context,
            ref,
            selected,
            groupCode,
            item,
          ),
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: _ProjectAction.updateGithub,
              child: Text('Cập nhật GitHub'),
            ),
            PopupMenuItem(
              value: _ProjectAction.deleteProject,
              child: Text('Xóa project'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    _ProjectAction action,
    String groupCode,
    Map<String, dynamic> item,
  ) {
    switch (action) {
      case _ProjectAction.updateGithub:
        return _updateGithub(context, ref, groupCode, item);
      case _ProjectAction.deleteProject:
        return _deleteProject(context, ref, groupCode);
    }
  }

  Future<void> _deleteProject(
    BuildContext context,
    WidgetRef ref,
    String groupCode,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa project?'),
        content: Text(
          'Project của nhóm $groupCode sẽ bị xóa. '
          'Dữ liệu tích hợp liên quan có thể không còn truy cập được.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa project'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final success = await ref
        .read(adminProjectActionsProvider.notifier)
        .deleteProject(groupCode);
    if (!context.mounted) return;
    _showResult(
      context,
      success
          ? 'Đã xóa project của nhóm $groupCode.'
          : 'Không thể xóa project.',
    );
  }

  Future<void> _updateGithub(
    BuildContext context,
    WidgetRef ref,
    String groupCode,
    Map<String, dynamic> item,
  ) async {
    final data = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _GithubIntegrationDialog(item: item),
    );
    if (data == null || !context.mounted) return;

    final success = await ref
        .read(adminProjectActionsProvider.notifier)
        .updateGithub(groupCode, data);
    if (!context.mounted) return;
    _showResult(
      context,
      success
          ? 'Đã cập nhật GitHub cho nhóm $groupCode.'
          : 'Không thể cập nhật GitHub.',
    );
  }

  void _showResult(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

enum _ProjectAction { updateGithub, deleteProject }

class _GithubIntegrationDialog extends StatefulWidget {
  const _GithubIntegrationDialog({required this.item});

  final Map<String, dynamic> item;

  @override
  State<_GithubIntegrationDialog> createState() =>
      _GithubIntegrationDialogState();
}

class _GithubIntegrationDialogState extends State<_GithubIntegrationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ownerController;
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  final _tokenController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ownerController = TextEditingController(
      text: adminText(widget.item, 'repoOwner'),
    );
    _nameController = TextEditingController(
      text: adminText(widget.item, 'repoName'),
    );
    _urlController = TextEditingController(
      text: adminText(widget.item, 'repoUrl'),
    );
  }

  @override
  void dispose() {
    _ownerController.dispose();
    _nameController.dispose();
    _urlController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Cập nhật GitHub'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _ownerController,
                  decoration: const InputDecoration(labelText: 'Repo owner'),
                ),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Repo name'),
                ),
                TextFormField(
                  controller: _urlController,
                  decoration: const InputDecoration(labelText: 'Repo URL'),
                  validator: (_) => _hasAnyValue()
                      ? null
                      : 'Nhập ít nhất một thông tin GitHub.',
                ),
                TextFormField(
                  controller: _tokenController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'API token mới (không bắt buộc)',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: _submit,
            child: const Text('Cập nhật'),
          ),
        ],
      );

  bool _hasAnyValue() => [
        _ownerController,
        _nameController,
        _urlController,
        _tokenController,
      ].any((controller) => controller.text.trim().isNotEmpty);

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final data = <String, dynamic>{
      'repoOwner': _ownerController.text.trim(),
      'repoName': _nameController.text.trim(),
      'repoUrl': _urlController.text.trim(),
    };
    final token = _tokenController.text.trim();
    if (token.isNotEmpty) data['apiToken'] = token;
    Navigator.pop(context, data);
  }
}
