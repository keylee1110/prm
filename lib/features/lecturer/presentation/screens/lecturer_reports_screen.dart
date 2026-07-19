import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/lecturer_models.dart';
import '../../data/repository/lecturer_repository.dart';
import '../providers/lecturer_provider.dart';

class LecturerReportsScreen extends ConsumerStatefulWidget {
  const LecturerReportsScreen({super.key});

  @override
  ConsumerState<LecturerReportsScreen> createState() =>
      _LecturerReportsScreenState();
}

class _LecturerReportsScreenState extends ConsumerState<LecturerReportsScreen> {
  String? _selectedGroup;
  String? _exporting;

  @override
  Widget build(BuildContext context) {
    final groupsState = ref.watch(lecturerGroupsProvider);
    return groupsState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ErrorView(
        onRetry: () => ref.invalidate(lecturerGroupsProvider),
      ),
      data: (groups) {
        if (groups.isEmpty) {
          return const Center(child: Text('Không có nhóm để xem báo cáo.'));
        }
        final selectedCode = groups.any(
          (group) => group.groupCode == _selectedGroup,
        )
            ? _selectedGroup!
            : groups.first.groupCode;
        final reports = ref.watch(lecturerReportsProvider(selectedCode));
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
                        child: Text(
                          '${group.groupCode} - '
                          '${group.projectName.isEmpty ? 'Dự án' : group.projectName}',
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) => setState(() => _selectedGroup = value),
              ),
            ),
            Expanded(
              child: reports.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _ErrorView(
                  onRetry: () =>
                      ref.invalidate(lecturerReportsProvider(selectedCode)),
                ),
                data: (items) => RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(lecturerReportsProvider(selectedCode).future),
                  child: items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 140),
                            Center(
                                child: Text('Nhóm chưa có báo cáo tiến độ.')),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) => _ReportCard(
                            report: items[index],
                            exporting: _exporting,
                            onExport: (format) => _export(
                              selectedCode,
                              items[index].reportId,
                              format,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _export(String groupCode, int reportId, String format) async {
    final exportKey = '$reportId:$format';
    setState(() => _exporting = exportKey);
    try {
      final bytes = await ref
          .read(lecturerRepositoryProvider)
          .exportProgressReport(groupCode, reportId, format);
      final extension = format == 'pdf' ? 'pdf' : 'doc';
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}${Platform.pathSeparator}'
        'progress-report-$groupCode-$reportId.$extension',
      );
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)]),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = null);
    }
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.exporting,
    required this.onExport,
  });

  final LecturerProgressReport report;
  final String? exporting;
  final ValueChanged<String> onExport;

  @override
  Widget build(BuildContext context) {
    final date = report.displayDate;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(report.reportType,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              report.generatedByName.isEmpty
                  ? 'Không rõ người tạo'
                  : 'Tạo bởi ${report.generatedByName}',
            ),
            if (date != null) Text('${date.day}/${date.month}/${date.year}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: exporting == null ? () => onExport('pdf') : null,
                  icon: exporting == '${report.reportId}:pdf'
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('PDF'),
                ),
                OutlinedButton.icon(
                  onPressed: exporting == null ? () => onExport('word') : null,
                  icon: exporting == '${report.reportId}:word'
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.description_outlined),
                  label: const Text('Word'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Tải lại'),
        ),
      );
}
