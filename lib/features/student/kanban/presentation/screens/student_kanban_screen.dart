import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../task/presentation/providers/task_actions.dart';
import '../../../task/presentation/providers/task_provider.dart';
import '../../../data/models/json_map.dart';
import '../../../group/data/models/group_models.dart';
import '../../../task/data/models/student_task.dart';

import '../../../group/presentation/providers/group_provider.dart';
import '../../../presentation/widgets/async_state_view.dart';
import '../../../requirement/presentation/providers/requirement_actions.dart';
import '../../../requirement/presentation/providers/requirement_provider.dart';
import '../../../integration/data/repository/integration_repository.dart';
import '../../../integration/presentation/providers/integration_actions.dart';
import '../../../integration/presentation/providers/integration_provider.dart';

class StudentKanbanScreen extends ConsumerWidget {
  const StudentKanbanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(myGroupProvider);
    return group.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AsyncErrorView(
        error: error,
        onRetry: () => ref.invalidate(myGroupProvider),
      ),
      data: (data) {
        if (data == null) {
          return const EmptyStateView(
            title: 'Chưa có nhóm',
            message: 'Bạn cần được xếp nhóm trước khi dùng Kanban.',
          );
        }
        return DefaultTabController(
          length: 3,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(text: 'Issues'),
                  Tab(text: 'Yêu cầu'),
                  Tab(text: 'Công việc'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _IssuesTab(group: data),
                    _RequirementsTab(group: data),
                    _GroupTasksTab(group: data),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _IssuesTab extends ConsumerStatefulWidget {
  const _IssuesTab({required this.group});

  final StudentGroup group;

  @override
  ConsumerState<_IssuesTab> createState() => _IssuesTabState();
}

class _IssuesTabState extends ConsumerState<_IssuesTab> {
  final _searchController = TextEditingController();
  String _status = 'ALL';
  bool _syncing = false;

  StudentGroup get group => widget.group;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final issues = ref.watch(groupIssuesProvider(group.groupCode));
    final syncStatus = ref.watch(issueSyncStatusProvider(group.groupCode));
    final isRunning = ref.watch(integrationActionsProvider).isLoading;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Column(
            children: [
              _SyncStatusCard(
                value: syncStatus,
                isLeader: group.isLeader,
                isSyncing: _syncing || isRunning,
                onSync: _syncIssues,
                onRetry: () =>
                    ref.invalidate(issueSyncStatusProvider(group.groupCode)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Tìm issue',
                  hintText: 'Issue key, tiêu đề hoặc người phụ trách',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Xóa từ khóa',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Trạng thái',
                  prefixIcon: Icon(Icons.filter_list),
                ),
                items: const [
                  DropdownMenuItem(value: 'ALL', child: Text('Tất cả')),
                  DropdownMenuItem(value: 'TO DO', child: Text('To Do')),
                  DropdownMenuItem(
                    value: 'IN PROGRESS',
                    child: Text('In Progress'),
                  ),
                  DropdownMenuItem(value: 'DONE', child: Text('Done')),
                ],
                onChanged: (value) => setState(() => _status = value ?? 'ALL'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _JsonList(
            value: issues.whenData(_filterIssues),
            emptyMessage: _searchController.text.isEmpty && _status == 'ALL'
                ? 'Chưa có issue từ Jira.'
                : 'Không có issue phù hợp với bộ lọc.',
            title: (item) => _text(item, 'issueKey', fallbackKey: 'key'),
            subtitle: (item) => _text(item, 'summary', fallbackKey: 'title'),
            tags: (item) => [
              _text(item, 'issueType'),
              _normalizedIssueStatus(_text(item, 'status')),
              _text(item, 'priority'),
            ],
            onTap: (item) => _showIssue(context, item),
            onRetry: () => ref.invalidate(groupIssuesProvider(group.groupCode)),
            onRefresh: () {
              ref.invalidate(issueSyncStatusProvider(group.groupCode));
              return ref.refresh(groupIssuesProvider(group.groupCode).future);
            },
          ),
        ),
      ],
    );
  }

  List<JsonMap> _filterIssues(List<JsonMap> items) {
    final query = _searchController.text.trim().toLowerCase();
    return items.where((item) {
      final status = _normalizedIssueStatus(_text(item, 'status'));
      final matchesStatus = _status == 'ALL' || status == _status;
      final matchesQuery = query.isEmpty ||
          [
            _text(item, 'issueKey', fallbackKey: 'key'),
            _text(item, 'summary', fallbackKey: 'title'),
            _text(item, 'assigneeName'),
          ].any((value) => value.toLowerCase().contains(query));
      return matchesStatus && matchesQuery;
    }).toList(growable: false);
  }

  Future<void> _syncIssues() async {
    setState(() => _syncing = true);
    try {
      final success = await ref
          .read(integrationActionsProvider.notifier)
          .syncIssues(group.groupCode);
      if (!success) {
        final error = ref.read(integrationActionsProvider).error;
        if (mounted) _showSnack(error?.toString() ?? 'Không thể đồng bộ Jira.');
        return;
      }

      _SyncSummary? latest;
      for (var attempt = 0; attempt < 8; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        if (!mounted) return;
        try {
          latest = _SyncSummary.fromJson(
            await ref
                .read(integrationRepositoryProvider)
                .getIssueSyncStatus(group.groupCode),
          );
          if (!latest.isSyncing) break;
        } catch (_) {
          break;
        }
      }
      ref.invalidate(groupIssuesProvider(group.groupCode));
      ref.invalidate(issueSyncStatusProvider(group.groupCode));
      if (!mounted) return;
      if (latest?.failed == true) {
        _showSnack(
          latest!.message.isEmpty ? 'Đồng bộ Jira thất bại.' : latest.message,
        );
      } else {
        _showSnack('Đã cập nhật dữ liệu Jira.');
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showIssue(BuildContext context, JsonMap item) async {
    final issueKey = _text(item, 'issueKey', fallbackKey: 'key');
    if (issueKey.isEmpty) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final detail =
          await ref.read(integrationRepositoryProvider).getIssue(issueKey);
      if (!context.mounted) return;
      Navigator.pop(context);
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _IssueDetailsSheet(issue: detail),
      );
    } catch (error) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

class _SyncStatusCard extends StatelessWidget {
  const _SyncStatusCard({
    required this.value,
    required this.isLeader,
    required this.isSyncing,
    required this.onSync,
    required this.onRetry,
  });

  final AsyncValue<JsonMap> value;
  final bool isLeader;
  final bool isSyncing;
  final VoidCallback onSync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: value.when(
          loading: () => const Row(
            children: [
              SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text('Đang kiểm tra trạng thái Jira...'),
            ],
          ),
          error: (_, __) => Row(
            children: [
              const Expanded(child: Text('Chưa đọc được trạng thái Jira.')),
              TextButton(onPressed: onRetry, child: const Text('Thử lại')),
            ],
          ),
          data: (data) {
            final summary = _SyncSummary.fromJson(data);
            return Row(
              children: [
                Icon(
                  summary.failed
                      ? Icons.error_outline
                      : summary.isSyncing
                          ? Icons.sync
                          : Icons.cloud_done_outlined,
                  color: summary.failed
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jira: ${summary.label}',
                        style: theme.textTheme.titleSmall,
                      ),
                      if (summary.lastSynced != null)
                        Text(
                          'Cập nhật: ${_formatDateTime(summary.lastSynced)}',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                if (isLeader)
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: isSyncing || summary.isSyncing ? null : onSync,
                      icon: isSyncing || summary.isSyncing
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync),
                      label: const Text('Đồng bộ'),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _IssueDetailsSheet extends StatelessWidget {
  const _IssueDetailsSheet({required this.issue});

  final JsonMap issue;

  @override
  Widget build(BuildContext context) {
    final key = _text(issue, 'issueKey', fallbackKey: 'key');
    final status = _normalizedIssueStatus(_text(issue, 'status'));
    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: .82,
        minChildSize: .5,
        maxChildSize: .95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(key, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Text(
              _valueOrDash(_text(issue, 'summary')),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(_valueOrDash(_text(issue, 'issueType')))),
                Chip(label: Text(_valueOrDash(_text(issue, 'priority')))),
                Chip(label: Text(_valueOrDash(status))),
              ],
            ),
            const SizedBox(height: 20),
            _DetailSection(
              title: 'Thông tin',
              values: {
                'Người phụ trách': _text(issue, 'assigneeName'),
                'Sprint': _text(issue, 'sprintName'),
                'Trạng thái sprint': _text(issue, 'sprintState'),
                'Ngày tạo': _formatDateTime(
                  issue['createdDate'] ?? issue['createdAt'],
                ),
                'Ngày cập nhật': _formatDateTime(
                  issue['updatedDate'] ?? issue['updatedAt'],
                ),
                'Lần đồng bộ cuối': _formatDateTime(issue['lastSynced']),
              },
            ),
            const SizedBox(height: 16),
            Text('Mô tả', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SelectableText(
              _text(issue, 'description').isEmpty
                  ? 'Không có mô tả.'
                  : _text(issue, 'description'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.values});

  final String title;
  final Map<String, String> values;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: values.entries
                .map(
                  (entry) => ListTile(
                    dense: true,
                    title: Text(entry.key),
                    subtitle: Text(_valueOrDash(entry.value)),
                  ),
                )
                .toList(growable: false),
          ),
        ),
      ],
    );
  }
}

class _SyncSummary {
  const _SyncSummary({
    required this.label,
    required this.isSyncing,
    required this.failed,
    required this.message,
    this.lastSynced,
  });

  factory _SyncSummary.fromJson(JsonMap data) {
    final raw = (data['status'] ??
            data['syncStatus'] ??
            data['state'] ??
            data['jobStatus'] ??
            '')
        .toString()
        .trim();
    final normalized = raw.toUpperCase().replaceAll(RegExp(r'[\s-]'), '_');
    final booleanSyncing = [
      data['isSyncing'],
      data['syncing'],
      data['inProgress'],
      data['isRunning'],
    ].whereType<bool>().firstOrNull;
    const active = {
      'RUNNING',
      'IN_PROGRESS',
      'PROCESSING',
      'PENDING',
      'SYNCING',
    };
    final failed = data['success'] == false ||
        normalized == 'FAILED' ||
        normalized == 'ERROR';
    final isSyncing = booleanSyncing ?? active.contains(normalized);
    return _SyncSummary(
      label: raw.isEmpty
          ? failed
              ? 'FAILED'
              : isSyncing
                  ? 'SYNCING'
                  : 'READY'
          : raw,
      isSyncing: isSyncing,
      failed: failed,
      message: (data['message'] ?? data['detail'] ?? data['description'] ?? '')
          .toString(),
      lastSynced: data['lastSynced'] ??
          data['lastSyncAt'] ??
          data['syncedAt'] ??
          data['updatedAt'],
    );
  }

  final String label;
  final bool isSyncing;
  final bool failed;
  final String message;
  final dynamic lastSynced;
}

String _normalizedIssueStatus(String status) {
  final value = status.trim().toLowerCase().replaceAll(RegExp(r'[_-]'), ' ');
  return switch (value) {
    'done' => 'DONE',
    'to do' || 'todo' => 'TO DO',
    'in progress' || 'inprogress' => 'IN PROGRESS',
    _ => status,
  };
}

String _formatDateTime(dynamic value) {
  if (value == null || value.toString().isEmpty) return '-';
  final date = DateTime.tryParse(value.toString())?.toLocal();
  if (date == null) return value.toString();
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year} '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}

String _valueOrDash(String value) => value.trim().isEmpty ? '-' : value;

class _RequirementsTab extends ConsumerWidget {
  const _RequirementsTab({required this.group});

  final StudentGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requirements = ref.watch(groupRequirementsProvider(group.groupCode));
    return Scaffold(
      body: Column(
        children: [
          if (group.isLeader)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => ref
                      .read(requirementActionsProvider.notifier)
                      .importRequirements(group.groupCode),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Nhập yêu cầu từ Jira'),
                ),
              ),
            ),
          Expanded(
            child: _JsonList(
              value: requirements,
              emptyMessage: 'Chưa có yêu cầu.',
              title: (item) =>
                  '${_text(item, 'requirementCode')} · ${_text(item, 'title')}',
              subtitle: (item) => _text(item, 'description'),
              tags: (item) => [
                _text(item, 'requirementType'),
                _text(item, 'priority'),
                _text(item, 'jiraStatus'),
              ],
              onRetry: () =>
                  ref.invalidate(groupRequirementsProvider(group.groupCode)),
              onRefresh: () => ref.refresh(
                groupRequirementsProvider(group.groupCode).future,
              ),
              trailing: group.isLeader
                  ? (item) => PopupMenuButton<String>(
                        onSelected: (action) {
                          if (action == 'edit') {
                            _showRequirementForm(context, ref, group, item);
                          } else {
                            _deleteRequirement(context, ref, group, item);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                              value: 'edit', child: Text('Chỉnh sửa')),
                          PopupMenuItem(value: 'delete', child: Text('Xóa')),
                        ],
                      )
                  : null,
            ),
          ),
        ],
      ),
      floatingActionButton: group.isLeader
          ? FloatingActionButton(
              onPressed: () => _showRequirementForm(context, ref, group, null),
              tooltip: 'Thêm yêu cầu',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Future<void> _showRequirementForm(
    BuildContext context,
    WidgetRef ref,
    StudentGroup group,
    JsonMap? existing,
  ) async {
    final code = TextEditingController(
      text: _text(existing, 'requirementCode'),
    );
    final title = TextEditingController(text: _text(existing, 'title'));
    final description = TextEditingController(
      text: _text(existing, 'description'),
    );
    final key = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
        ),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: code,
                enabled: existing == null,
                decoration: const InputDecoration(labelText: 'Mã yêu cầu'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Tiêu đề'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: description,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Mô tả'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    final success = await ref
                        .read(requirementActionsProvider.notifier)
                        .saveRequirement(
                          group.groupCode,
                          {
                            if (existing == null)
                              'requirementCode': code.text.trim(),
                            'title': title.text.trim(),
                            'description': description.text.trim(),
                            'requirementType':
                                _text(existing, 'requirementType').isEmpty
                                    ? 'FUNCTIONAL'
                                    : _text(existing, 'requirementType'),
                            'priority': _text(existing, 'priority').isEmpty
                                ? 'MEDIUM'
                                : _text(existing, 'priority'),
                          },
                          requirementId: _nullableInt(
                            existing?['requirementId'],
                          ),
                        );
                    if (success && sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                  child: Text(
                    existing == null ? 'Tạo yêu cầu' : 'Lưu thay đổi',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    code.dispose();
    title.dispose();
    description.dispose();
  }

  Future<void> _deleteRequirement(
    BuildContext context,
    WidgetRef ref,
    StudentGroup group,
    JsonMap item,
  ) async {
    final confirmed = await _confirmDelete(context, _text(item, 'title'));
    final id = _nullableInt(item['requirementId']);
    if (confirmed && id != null) {
      await ref
          .read(requirementActionsProvider.notifier)
          .deleteRequirement(group.groupCode, id);
    }
  }
}

class _GroupTasksTab extends ConsumerWidget {
  const _GroupTasksTab({required this.group});

  final StudentGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(groupTasksProvider(group.groupCode));
    return Scaffold(
      body: tasks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AsyncErrorView(
          error: error,
          onRetry: () => ref.invalidate(groupTasksProvider(group.groupCode)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyStateView(
              title: 'Chưa có công việc nhóm',
              message: 'Trưởng nhóm có thể tạo công việc mới.',
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.refresh(groupTasksProvider(group.groupCode).future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final task = items[index];
                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    minVerticalPadding: 12,
                    title: Text(task.title),
                    subtitle: Text('${task.status} · ${task.priority}'),
                    trailing: group.isLeader
                        ? PopupMenuButton<String>(
                            onSelected: (action) async {
                              if (action == 'edit') {
                                await _showTaskForm(
                                  context,
                                  ref,
                                  existing: task,
                                );
                                return;
                              }
                              final confirmed = await _confirmDelete(
                                context,
                                task.title,
                              );
                              if (confirmed) {
                                await ref
                                    .read(taskActionsProvider.notifier)
                                    .deleteGroupTask(
                                      group.groupCode,
                                      task.taskId,
                                    );
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Chỉnh sửa'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Xóa'),
                              ),
                            ],
                          )
                        : null,
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: group.isLeader
          ? FloatingActionButton(
              onPressed: () => _showCreationMenu(context, ref),
              tooltip: 'Thêm công việc',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Future<void> _showCreationMenu(BuildContext context, WidgetRef ref) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add_task),
              title: const Text('Tạo thủ công'),
              onTap: () => Navigator.pop(context, 'manual'),
            ),
            ListTile(
              leading: const Icon(Icons.sync_alt),
              title: const Text('Tạo từ Jira issue'),
              onTap: () => Navigator.pop(context, 'jira'),
            ),
            ListTile(
              leading: const Icon(Icons.download_for_offline_outlined),
              title: const Text('Nhập các task được giao từ Jira'),
              onTap: () => Navigator.pop(context, 'import-assigned'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'import-assigned') {
      await _importAssignedTasks(context, ref);
    } else if (choice == 'jira') {
      await _showJiraTaskForm(context, ref);
    } else {
      await _showTaskForm(context, ref);
    }
  }

  Future<void> _importAssignedTasks(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Nhập task từ Jira?'),
            content: const Text(
              'Hệ thống sẽ nhập các Jira task đang được giao cho thành viên '
              'trong nhóm.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Nhập task'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !context.mounted) return;

    final success = await ref
        .read(taskActionsProvider.notifier)
        .importAssignedTasksFromJira(group.groupCode);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Đã nhập các task được giao từ Jira.'
              : 'Không thể nhập task từ Jira. Vui lòng thử lại.',
        ),
      ),
    );
  }

  Future<void> _showTaskForm(
    BuildContext context,
    WidgetRef ref, {
    StudentTask? existing,
  }) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final description = TextEditingController(
      text: existing?.description ?? '',
    );
    final key = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
        ),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Tiêu đề'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: description,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Mô tả'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    final success = await ref
                        .read(taskActionsProvider.notifier)
                        .saveGroupTask(
                            group.groupCode,
                            {
                              'title': title.text.trim(),
                              'description': description.text.trim(),
                              'status': existing?.status ?? 'TODO',
                              'priority': existing?.priority ?? 'MEDIUM',
                              if (existing?.assignedTo != null)
                                'assignedTo': existing!.assignedTo,
                            },
                            taskId: existing?.taskId);
                    if (success && sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                  child: Text(
                    existing == null ? 'Tạo công việc' : 'Lưu thay đổi',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    title.dispose();
    description.dispose();
  }

  Future<void> _showJiraTaskForm(BuildContext context, WidgetRef ref) async {
    final issueKey = TextEditingController();
    final title = TextEditingController();
    final key = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
        ),
        child: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: issueKey,
                decoration: const InputDecoration(labelText: 'Jira issue key'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: title,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề thay thế',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    final success = await ref
                        .read(taskActionsProvider.notifier)
                        .createGroupTaskFromJira(group.groupCode, {
                      'issueKey': issueKey.text.trim(),
                      'titleOverride': title.text.trim(),
                    });
                    if (success && sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                  child: const Text('Tạo từ Jira'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    issueKey.dispose();
    title.dispose();
  }
}

class _JsonList extends StatelessWidget {
  const _JsonList({
    required this.value,
    required this.emptyMessage,
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.onRetry,
    required this.onRefresh,
    this.trailing,
    this.onTap,
  });

  final AsyncValue<List<JsonMap>> value;
  final String emptyMessage;
  final String Function(JsonMap) title;
  final String Function(JsonMap) subtitle;
  final List<String> Function(JsonMap) tags;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final Widget Function(JsonMap)? trailing;
  final ValueChanged<JsonMap>? onTap;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AsyncErrorView(error: error, onRetry: onRetry),
      data: (items) {
        if (items.isEmpty) {
          return EmptyStateView(
            title: 'Chưa có dữ liệu',
            message: emptyMessage,
          );
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final visibleTags = tags(item).where((tag) => tag.isNotEmpty);
              return Card(
                margin: EdgeInsets.zero,
                child: InkWell(
                  onTap: onTap == null ? null : () => onTap!(item),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title(item),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (trailing != null) trailing!(item),
                          ],
                        ),
                        if (subtitle(item).isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            subtitle(item),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (visibleTags.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            children: visibleTags
                                .map((tag) => Chip(label: Text(tag)))
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

String _text(JsonMap? item, String key, {String? fallbackKey}) {
  if (item == null) return '';
  return (item[key] ?? (fallbackKey == null ? null : item[fallbackKey]) ?? '')
      .toString();
}

int? _nullableInt(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text),
      _ => null,
    };

String? _required(String? value) =>
    value == null || value.trim().isEmpty ? 'Trường này là bắt buộc' : null;

Future<bool> _confirmDelete(BuildContext context, String title) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc muốn xóa "$title"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa'),
            ),
          ],
        ),
      ) ??
      false;
}
