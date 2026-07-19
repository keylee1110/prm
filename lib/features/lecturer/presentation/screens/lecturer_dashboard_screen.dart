import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/lecturer_models.dart';
import '../providers/lecturer_provider.dart';
import 'lecturer_group_details_screen.dart';

class LecturerDashboardScreen extends ConsumerWidget {
  const LecturerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(lecturerGroupsProvider);
    return groups.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _LoadError(
        message: 'Không thể tải danh sách nhóm.',
        onRetry: () => ref.invalidate(lecturerGroupsProvider),
      ),
      data: (items) => RefreshIndicator(
        onRefresh: () => ref.refresh(lecturerGroupsProvider.future),
        child: items.isEmpty
            ? const _EmptyGroups()
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: items.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Nhóm đang hướng dẫn',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    );
                  }
                  return _GroupCard(group: items[index - 1]);
                },
              ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final LecturerGroup group;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LecturerGroupDetailsScreen(
              groupCode: group.groupCode,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      group.groupCode,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (group.status.isNotEmpty)
                    Chip(label: Text(group.status.toUpperCase())),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                group.projectName.isEmpty ? 'Chưa có dự án' : group.projectName,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.group_outlined, size: 18),
                  const SizedBox(width: 6),
                  Text('${group.memberCount} thành viên'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyGroups extends StatelessWidget {
  const _EmptyGroups();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 160),
        Icon(Icons.group_off_outlined, size: 64),
        SizedBox(height: 12),
        Center(child: Text('Bạn chưa được phân công hướng dẫn nhóm nào.')),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}
