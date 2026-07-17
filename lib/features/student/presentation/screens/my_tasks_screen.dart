import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../task/presentation/providers/task_actions.dart';
import '../../task/presentation/providers/task_provider.dart';
import '../../data/models/student_models.dart';

import '../widgets/async_state_view.dart';
import '../../integration/data/repository/integration_repository.dart';

class MyTasksScreen extends ConsumerStatefulWidget {
  const MyTasksScreen({super.key});

  @override
  ConsumerState<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends ConsumerState<MyTasksScreen> {
  String _query = '';
  String _status = 'ALL';

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(myTasksProvider);
    final action = ref.watch(taskActionsProvider);
    ref.listen(taskActionsProvider, (_, next) {
      next.whenOrNull(
        error: (error, _) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        ),
      );
    });

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: SearchBar(
            hintText: 'Tìm công việc',
            leading: const Icon(Icons.search),
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: ['ALL', 'TODO', 'IN_PROGRESS', 'DONE'].map((status) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(_statusLabel(status)),
                  selected: _status == status,
                  onSelected: (_) => setState(() => _status = status),
                ),
              );
            }).toList(growable: false),
          ),
        ),
        if (action.isLoading) const LinearProgressIndicator(),
        Expanded(
          child: tasks.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => AsyncErrorView(
              error: error,
              onRetry: () => ref.invalidate(myTasksProvider),
            ),
            data: (items) {
              final filtered = items.where((task) {
                final matchesStatus = _status == 'ALL' ||
                    _normalizedStatus(task.status) == _status;
                final matchesQuery = _query.isEmpty ||
                    task.title.toLowerCase().contains(_query) ||
                    task.jiraIssueKey.toLowerCase().contains(_query);
                return matchesStatus && matchesQuery;
              }).toList(growable: false);
              if (filtered.isEmpty) {
                return const EmptyStateView(
                  title: 'Không có công việc',
                  message: 'Hãy đổi bộ lọc hoặc kéo xuống để tải lại.',
                  icon: Icons.task_alt,
                );
              }
              return RefreshIndicator(
                onRefresh: () => ref.refresh(myTasksProvider.future),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _TaskCard(
                    task: filtered[index],
                    onTap: () => _showTask(filtered[index]),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showTask(StudentTask task) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(task.description.isEmpty
                  ? 'Không có mô tả.'
                  : task.description),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => _showCommitSuggestion(context, task),
                  icon: const Icon(Icons.commit),
                  label: const Text('Tạo commit message'),
                ),
              ),
              const SizedBox(height: 12),
              if (_normalizedStatus(task.status) != 'DONE')
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed:
                              _normalizedStatus(task.status) == 'IN_PROGRESS'
                                  ? null
                                  : () async {
                                      Navigator.pop(context);
                                      await ref
                                          .read(taskActionsProvider.notifier)
                                          .updateTaskStatus(
                                              task.taskId, 'IN_PROGRESS');
                                    },
                          child: const Text('Bắt đầu'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: () async {
                            Navigator.pop(context);
                            await ref
                                .read(taskActionsProvider.notifier)
                                .completeTask(task.taskId);
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Hoàn thành'),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCommitSuggestion(
    BuildContext sheetContext,
    StudentTask task,
  ) async {
    final message = TextEditingController();
    final result = await showDialog<String>(
      context: sheetContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tạo commit message'),
        content: TextField(
          controller: message,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Ghi chú thêm',
            hintText: 'Không bắt buộc',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, message.text),
            child: const Text('Tạo'),
          ),
        ],
      ),
    );
    message.dispose();
    if (result == null) return;
    try {
      final customMessage = result.trim().isEmpty ? null : result.trim();

      final suggestion =
          await ref.read(integrationRepositoryProvider).generateCommitLine(
                taskId: task.taskId,
                jiraIssueKey: task.jiraIssueKey,
                customMessage: customMessage,
              );
      if (!sheetContext.mounted) return;
      await showDialog<void>(
        context: sheetContext,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Commit message'),
          content: SelectableText(
            suggestion.isEmpty ? 'API không trả về gợi ý.' : suggestion,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Đóng'),
            ),
            FilledButton.icon(
              onPressed: suggestion.isEmpty
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: suggestion));
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                    },
              icon: const Icon(Icons.copy),
              label: const Text('Sao chép'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!sheetContext.mounted) return;
      ScaffoldMessenger.of(sheetContext).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap});

  final StudentTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(task.title,
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                      label:
                          Text(_statusLabel(_normalizedStatus(task.status)))),
                  Chip(label: Text(task.priority)),
                  if (task.jiraIssueKey.isNotEmpty)
                    Chip(label: Text(task.jiraIssueKey)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _normalizedStatus(String status) =>
    status.trim().toUpperCase().replaceAll(' ', '_').replaceAll('-', '_');

String _statusLabel(String status) => switch (status) {
      'ALL' => 'Tất cả',
      'TODO' || 'TO_DO' => 'Cần làm',
      'IN_PROGRESS' => 'Đang làm',
      'DONE' || 'COMPLETED' => 'Hoàn thành',
      _ => status,
    };
