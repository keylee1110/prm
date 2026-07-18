import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/models/json_map.dart';
import '../../../group/data/models/group_models.dart';
import '../../../group/presentation/providers/group_provider.dart';

import '../../../presentation/widgets/async_state_view.dart';
import '../../data/repository/report_repository.dart';
import '../providers/report_actions.dart';
import '../providers/report_provider.dart' as report;

class ProgressReportsScreen extends ConsumerWidget {
  const ProgressReportsScreen({super.key});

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
            message: 'Báo cáo tiến độ được quản lý theo nhóm.',
          );
        }
        return _ReportsList(group: data);
      },
    );
  }
}

class _ReportsList extends ConsumerWidget {
  const _ReportsList({required this.group});

  final StudentGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(report.progressReportsProvider(group.groupCode));
    return Scaffold(
      body: reports.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AsyncErrorView(
            error: error,
            onRetry: () => ref
                .invalidate(report.progressReportsProvider(group.groupCode))),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyStateView(
              title: 'Chưa có báo cáo',
              message: 'Tạo báo cáo đầu tiên từ mẫu của dự án.',
              icon: Icons.assessment_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(
                report.progressReportsProvider(group.groupCode).future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    minVerticalPadding: 12,
                    leading: const Icon(Icons.assessment_outlined),
                    title: Text((item['reportType'] ?? 'Báo cáo').toString()),
                    subtitle: Text(
                      '${item['reportPeriodStart'] ?? '-'} – ${item['reportPeriodEnd'] ?? '-'}\n'
                      '${item['summary'] ?? ''}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    onTap: () => _showReport(context, ref, item),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: group.isLeader
          ? FloatingActionButton(
              onPressed: () => _showCreateForm(context, ref),
              tooltip: 'Tạo báo cáo',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Future<void> _showCreateForm(BuildContext context, WidgetRef ref) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final template = await ref
          .read(reportRepositoryProvider)
          .getProgressReportTemplate(group.groupCode);
      if (!context.mounted) return;
      Navigator.pop(context);
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => _ReportForm(group: group, template: template),
      );
    } catch (error) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _showReport(BuildContext context, WidgetRef ref, JsonMap item) {
    final rawData = item['reportData']?.toString() ?? '';
    String displayData = rawData;
    try {
      displayData =
          const JsonEncoder.withIndent('  ').convert(jsonDecode(rawData));
    } catch (_) {}
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .75,
        maxChildSize: .95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            Text(
              (item['reportType'] ?? 'Báo cáo').toString(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text((item['summary'] ?? '').toString()),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareExport(context, ref, item, 'pdf'),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('PDF'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareExport(context, ref, item, 'word'),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Word'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SelectableText(displayData.isEmpty
                ? 'Không có dữ liệu chi tiết.'
                : displayData),
          ],
        ),
      ),
    );
  }

  Future<void> _shareExport(
    BuildContext context,
    WidgetRef ref,
    JsonMap item,
    String format,
  ) async {
    final reportId = _intValue(item['reportId']);
    if (reportId == null) return;
    try {
      final bytes = await ref
          .read(reportRepositoryProvider)
          .exportProgressReport(group.groupCode, reportId, format);
      final extension = format == 'pdf' ? 'pdf' : 'doc';
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}${Platform.pathSeparator}report-$reportId.$extension',
      );
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)]),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }
}

class _ReportForm extends ConsumerStatefulWidget {
  const _ReportForm({required this.group, required this.template});

  final StudentGroup group;
  final JsonMap template;

  @override
  ConsumerState<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends ConsumerState<_ReportForm> {
  final _summary = TextEditingController();
  final _reportData = TextEditingController(text: '{}');
  DateTimeRange? _range;
  late String _reportType;

  List<String> get _types =>
      (widget.template['allowedReportTypes'] as List<dynamic>? ??
              const ['WEEKLY'])
          .map((value) => value.toString())
          .toList(growable: false);

  @override
  void initState() {
    super.initState();
    _reportType = _types.isEmpty ? 'WEEKLY' : _types.first;
    final template = widget.template['reportDataTemplate'];
    if (template != null) {
      _reportData.text = const JsonEncoder.withIndent('  ').convert(template);
    }
  }

  @override
  void dispose() {
    _summary.dispose();
    _reportData.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: _reportType,
            decoration: const InputDecoration(labelText: 'Loại báo cáo'),
            items: _types
                .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                .toList(growable: false),
            onChanged: (value) =>
                setState(() => _reportType = value ?? _reportType),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _pickRange,
              icon: const Icon(Icons.date_range),
              label: Text(
                _range == null
                    ? 'Chọn kỳ báo cáo'
                    : '${_apiDate(_range!.start)} – ${_apiDate(_range!.end)}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _summary,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Tóm tắt'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reportData,
            minLines: 4,
            maxLines: 8,
            decoration:
                const InputDecoration(labelText: 'Dữ liệu báo cáo (JSON)'),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _save,
              child: const Text('Tạo báo cáo'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _range,
    );
    if (selected != null) setState(() => _range = selected);
  }

  Future<void> _save() async {
    dynamic reportData;
    try {
      reportData = jsonDecode(_reportData.text);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dữ liệu báo cáo phải là JSON hợp lệ.')),
      );
      return;
    }
    final success =
        await ref.read(reportActionsProvider.notifier).createProgressReport(
      widget.group.groupCode,
      {
        'reportType': _reportType,
        'reportPeriodStart': _range == null ? null : _apiDate(_range!.start),
        'reportPeriodEnd': _range == null ? null : _apiDate(_range!.end),
        'reportData': reportData,
        'summary': _summary.text.trim(),
      },
    );
    if (success && mounted) Navigator.pop(context);
  }
}

String _apiDate(DateTime value) => '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

int? _intValue(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text),
      _ => null,
    };
