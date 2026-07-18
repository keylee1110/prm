import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:jgms_mobile/features/student/data/models/student_models.dart';
import 'package:jgms_mobile/features/student/integration/presentation/providers/integration_provider.dart';
import 'package:jgms_mobile/features/student/group/presentation/providers/group_provider.dart';
import 'package:jgms_mobile/features/student/presentation/widgets/async_state_view.dart';

class GithubStatsScreen extends ConsumerStatefulWidget {
  const GithubStatsScreen({super.key});

  @override
  ConsumerState<GithubStatsScreen> createState() => _GithubStatsScreenState();
}

class _GithubStatsScreenState extends ConsumerState<GithubStatsScreen> {
  DateTimeRange? _range;

  @override
  Widget build(BuildContext context) {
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
            message: 'Thống kê GitHub cần một dự án nhóm.',
          );
        }
        final query = CommitStatisticsQuery(
          data.groupCode,
          startDate: _range?.start,
          endDate: _range?.end,
        );
        final stats = ref.watch(groupCommitStatisticsProvider(query));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _pickRange,
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    _range == null
                        ? 'Chọn khoảng thời gian'
                        : '${_date(_range!.start)} – ${_date(_range!.end)}',
                  ),
                ),
              ),
            ),
            Expanded(
              child: stats.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => AsyncErrorView(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(groupCommitStatisticsProvider(query)),
                ),
                data: (value) => _StatsContent(
                    value: value,
                    onRefresh: () {
                      return ref
                          .refresh(groupCommitStatisticsProvider(query).future);
                    }),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: _range,
    );
    if (selected != null) setState(() => _range = selected);
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.value, required this.onRefresh});

  final JsonMap value;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final members = (value['members'] as List<dynamic>? ?? const [])
        .whereType<JsonMap>()
        .toList(growable: false);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 2.1,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: [
              _MetricCard(
                  label: 'Commits', value: _number(value['totalCommits'])),
              _MetricCard(
                  label: 'Additions', value: _number(value['totalAdditions'])),
              _MetricCard(
                  label: 'Deletions', value: _number(value['totalDeletions'])),
              _MetricCard(
                  label: 'Files thay đổi',
                  value: _number(value['totalChangedFiles'])),
            ],
          ),
          const SizedBox(height: 20),
          Text('Đóng góp thành viên',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (members.isEmpty)
            const Card(
                child: ListTile(title: Text('Chưa có dữ liệu thành viên')))
          else
            ...members.map(
              (member) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading:
                      const CircleAvatar(child: Icon(Icons.person_outline)),
                  title: Text(
                    (member['userName'] ?? member['fullName'] ?? 'Thành viên')
                        .toString(),
                  ),
                  subtitle: Text(
                    '${_number(member['totalCommits'])} commits · '
                    '+${_number(member['totalAdditions'])} / '
                    '-${_number(member['totalDeletions'])}',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}

String _number(dynamic value) => (value ?? 0).toString();

String _date(DateTime value) => '${value.day.toString().padLeft(2, '0')}/'
    '${value.month.toString().padLeft(2, '0')}/${value.year}';
