import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../providers/dashboard_provider.dart';
import '../../../presentation/widgets/async_state_view.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(studentDashboardProvider);
    return dashboard.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AsyncErrorView(
        error: error,
        onRetry: () => ref.invalidate(studentDashboardProvider),
      ),
      data: (data) => RefreshIndicator(
        onRefresh: () => ref.refresh(studentDashboardProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Text('Tổng quan', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            _StatusGrid(stats: data.tasksByStatus),
            const SizedBox(height: 16),
            _OverviewGrid(data: data),
            const SizedBox(height: 16),
            _CompletionCard(stats: data.tasksByStatus),
            const SizedBox(height: 16),
            _CommitCard(stats: data.commitStats),
          ],
        ),
      ),
    );
  }
}

class _StatusGrid extends StatelessWidget {
  const _StatusGrid({required this.stats});

  final TaskStatusStats stats;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Cần làm', stats.todoTasks, Colors.orange),
      ('Đang làm', stats.inProgressTasks, Colors.blue),
      ('Hoàn thành', stats.doneTasks, Colors.green),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 16) / 3;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) {
            return SizedBox(
              width: width,
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.$1,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      Text(
                        '${item.$2}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: stats.percentage(item.$2) / 100,
                        color: item.$3,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(growable: false),
        );
      },
    );
  }
}

class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid({required this.data});

  final StudentDashboard data;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Tổng công việc',
        '${data.tasksByStatus.totalTasks}',
        Icons.task_outlined
      ),
      (
        'Quá hạn',
        '${data.overview.overdueTasks}',
        Icons.warning_amber_outlined
      ),
      ('Tổng commit', '${data.commitStats.totalCommits}', Icons.commit),
      ('Commit tuần', '${data.commitStats.commitsThisWeek}', Icons.date_range),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(item.$3),
            title: Text(item.$2, style: Theme.of(context).textTheme.titleLarge),
            subtitle: Text(item.$1),
          ),
        );
      },
    );
  }
}

class _CompletionCard extends StatelessWidget {
  const _CompletionCard({required this.stats});

  final TaskStatusStats stats;

  @override
  Widget build(BuildContext context) {
    final completion = stats.percentage(stats.doneTasks);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(value: completion / 100),
                  Text('$completion%'),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Tỷ lệ hoàn thành'),
                subtitle: Text('Tính theo trạng thái công việc hiện tại'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommitCard extends StatelessWidget {
  const _CommitCard({required this.stats});

  final CommitStats stats;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hoạt động commit',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _DetailRow(label: 'Tuần này', value: '${stats.commitsThisWeek}'),
            _DetailRow(label: 'Tháng này', value: '${stats.commitsThisMonth}'),
            _DetailRow(
              label: 'Trung bình mỗi ngày',
              value: stats.averageCommitsPerDay.toStringAsFixed(2),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
