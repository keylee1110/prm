import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/lecturer_models.dart';
import '../providers/lecturer_provider.dart';

class LecturerCommitStatisticsScreen extends ConsumerStatefulWidget {
  const LecturerCommitStatisticsScreen({super.key});

  @override
  ConsumerState<LecturerCommitStatisticsScreen> createState() =>
      _LecturerCommitStatisticsScreenState();
}

class _LecturerCommitStatisticsScreenState
    extends ConsumerState<LecturerCommitStatisticsScreen> {
  String? _selectedGroup;

  @override
  Widget build(BuildContext context) {
    final groupsState = ref.watch(lecturerGroupsProvider);
    return groupsState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: FilledButton(
          onPressed: () => ref.invalidate(lecturerGroupsProvider),
          child: const Text('Tải lại'),
        ),
      ),
      data: (groups) {
        if (groups.isEmpty) {
          return const Center(child: Text('Không có nhóm để xem thống kê.'));
        }
        final selectedCode = groups.any(
          (group) => group.groupCode == _selectedGroup,
        )
            ? _selectedGroup!
            : groups.first.groupCode;
        final statistics =
            ref.watch(lecturerCommitStatisticsProvider(selectedCode));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<String>(
                initialValue: selectedCode,
                decoration: const InputDecoration(labelText: 'Nhóm'),
                items: groups
                    .map(
                      (group) => DropdownMenuItem(
                        value: group.groupCode,
                        child: Text(group.groupCode),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) => setState(() => _selectedGroup = value),
              ),
            ),
            Expanded(
              child: statistics.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: FilledButton(
                    onPressed: () => ref.invalidate(
                      lecturerCommitStatisticsProvider(selectedCode),
                    ),
                    child: const Text('Tải lại'),
                  ),
                ),
                data: (data) => RefreshIndicator(
                  onRefresh: () => ref.refresh(
                    lecturerCommitStatisticsProvider(selectedCode).future,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      _Summary(data: data),
                      const SizedBox(height: 12),
                      Text(
                        'Đóng góp thành viên',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      if (data.members.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child:
                                Center(child: Text('Chưa có dữ liệu commit.')),
                          ),
                        )
                      else
                        ...data.members.map(_MemberCard.new),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.data});

  final LecturerCommitStatistics data;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _Metric(
              label: 'Commits', value: data.totalCommits, icon: Icons.commit),
          _Metric(
            label: 'Additions',
            value: data.totalAdditions,
            icon: Icons.add_circle_outline,
          ),
          _Metric(
            label: 'Deletions',
            value: data.totalDeletions,
            icon: Icons.remove_circle_outline,
          ),
        ],
      );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 150,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Icon(icon),
                Text('$value',
                    style: Theme.of(context).textTheme.headlineSmall),
                Text(label),
              ],
            ),
          ),
        ),
      );
}

class _MemberCard extends StatelessWidget {
  const _MemberCard(this.member);

  final LecturerMemberCommitStatistics member;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(member.userName),
          subtitle: Text(
            '+${member.totalAdditions} / -${member.totalDeletions} • '
            '${member.commitFrequency.toStringAsFixed(2)}/ngày',
          ),
          trailing: Chip(label: Text('${member.totalCommits} commits')),
        ),
      );
}
