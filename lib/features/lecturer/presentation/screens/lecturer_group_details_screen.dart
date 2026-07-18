import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/lecturer_models.dart';
import '../providers/lecturer_provider.dart';

class LecturerGroupDetailsScreen extends ConsumerWidget {
  const LecturerGroupDetailsScreen({required this.groupCode, super.key});

  final String groupCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contextState = ref.watch(lecturerGroupContextProvider(groupCode));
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
              _GroupSummary(data: data),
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
                    _MembersList(items: data.members),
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
}

class _GroupSummary extends StatelessWidget {
  const _GroupSummary({required this.data});

  final LecturerGroupContext data;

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
            ],
          ),
        ],
      ),
    );
  }
}

class _MembersList extends StatelessWidget {
  const _MembersList({required this.items});

  final List<LecturerMember> items;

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
            trailing:
                member.isLeader ? const Chip(label: Text('Leader')) : null,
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
