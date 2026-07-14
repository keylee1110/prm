import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/student_models.dart';
import '../../group/presentation/providers/group_provider.dart';
import '../widgets/async_state_view.dart';

class MyGroupScreen extends ConsumerWidget {
  const MyGroupScreen({super.key});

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
            title: 'Bạn chưa được xếp nhóm',
            message:
                'Thông tin nhóm sẽ xuất hiện sau khi giảng viên phân công.',
            icon: Icons.groups_outlined,
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.refresh(myGroupProvider.future),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.list(
                  children: [
                    Text('Nhóm của tôi',
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 16),
                    _GroupSummary(group: data),
                    const SizedBox(height: 24),
                    Text(
                      'Thành viên (${data.members.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.separated(
                  itemCount: data.members.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) =>
                      _MemberCard(member: data.members[index]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GroupSummary extends StatelessWidget {
  const _GroupSummary({required this.group});

  final StudentGroup group;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(icon: Icons.tag, label: 'Mã nhóm', value: group.groupCode),
            _InfoRow(
                icon: Icons.book_outlined,
                label: 'Dự án',
                value: group.projectName),
            _InfoRow(
                icon: Icons.person_outline,
                label: 'Giảng viên',
                value: group.lecturerName),
            _InfoRow(
              icon: Icons.workspace_premium_outlined,
              label: 'Vai trò',
              value: group.isLeader ? 'Trưởng nhóm' : 'Thành viên',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(label),
        trailing: Flexible(
          child: Text(
            value.isEmpty ? '-' : value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member});

  final GroupMember member;

  @override
  Widget build(BuildContext context) {
    final name = member.fullName.isEmpty ? '?' : member.fullName;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        minVerticalPadding: 12,
        leading: CircleAvatar(
          child: Text(name.substring(0, 1).toUpperCase()),
        ),
        title: Text(name),
        subtitle: Text(member.email.isEmpty ? '-' : member.email),
        trailing: member.isLeader
            ? const Tooltip(
                message: 'Trưởng nhóm',
                child: Icon(Icons.workspace_premium, color: Colors.orange),
              )
            : null,
      ),
    );
  }
}
