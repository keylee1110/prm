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
import '../../../requirement/data/repository/requirement_repository.dart';
import '../../data/repository/srs_repository.dart';
import '../providers/srs_actions.dart';
import '../providers/srs_provider.dart' as srs;

class SrsDocumentsScreen extends ConsumerWidget {
  const SrsDocumentsScreen({super.key});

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
            message: 'Tài liệu SRS được quản lý theo dự án nhóm.',
          );
        }
        return _DocumentList(group: data);
      },
    );
  }
}

class _DocumentList extends ConsumerWidget {
  const _DocumentList({required this.group});

  final StudentGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = group.isLeader
        ? ref.watch(srs.srsDocumentsProvider(group.groupCode))
        : ref.watch(srs.memberSrsDocumentsProvider(group.groupCode));
    return Scaffold(
      body: documents.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => AsyncErrorView(
          error: error,
          onRetry: () => group.isLeader
              ? ref.invalidate(srs.srsDocumentsProvider(group.groupCode))
              : ref.invalidate(
                  srs.memberSrsDocumentsProvider(group.groupCode),
                ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyStateView(
              title: 'Chưa có tài liệu SRS',
              message: 'Trưởng nhóm có thể tạo tài liệu từ các yêu cầu.',
              icon: Icons.description_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: () => group.isLeader
                ? ref.refresh(
                    srs.srsDocumentsProvider(group.groupCode).future,
                  )
                : ref.refresh(
                    srs.memberSrsDocumentsProvider(group.groupCode).future,
                  ),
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
                    leading: const Icon(Icons.description_outlined),
                    title: Text((item['documentTitle'] ?? 'SRS').toString()),
                    subtitle: Text(
                      'Phiên bản ${item['version'] ?? '-'} · ${item['status'] ?? 'Draft'}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showDocument(context, ref, item),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: group.isLeader
          ? FloatingActionButton(
              onPressed: () => _showCreateOptions(context, ref),
              tooltip: 'Tạo tài liệu SRS',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Future<void> _showDocument(
    BuildContext context,
    WidgetRef ref,
    JsonMap item,
  ) async {
    final id = _intValue(item['documentId']);
    if (id == null) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final repository = ref.read(srsRepositoryProvider);
      final detail = group.isLeader
          ? await repository.getSrsDocument(group.groupCode, id)
          : await repository.getMemberSrsDocument(id);
      if (!context.mounted) return;
      Navigator.pop(context);
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: .8,
          maxChildSize: .95,
          builder: (context, controller) => ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            children: [
              Text(
                (detail['documentTitle'] ?? 'SRS').toString(),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (group.isLeader)
                    OutlinedButton.icon(
                      onPressed: () => _shareHtml(context, ref, id),
                      icon: const Icon(Icons.code),
                      label: const Text('HTML'),
                    ),
                  if (group.isLeader)
                    OutlinedButton.icon(
                      onPressed: () => _shareDoc(context, ref, id),
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Word'),
                    ),
                  if (!group.isLeader)
                    OutlinedButton.icon(
                      onPressed: () => _shareMemberDocument(context, ref, id),
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Táº£i xuá»‘ng'),
                    ),
                  if (group.isLeader)
                    OutlinedButton.icon(
                      onPressed: () => _showCreateForm(
                        context,
                        ref,
                        existing: detail,
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Sửa'),
                    ),
                  if (group.isLeader)
                    FilledButton.icon(
                      onPressed: () async {
                        final success = await ref
                            .read(srsActionsProvider.notifier)
                            .regenerateSrs(group.groupCode, id, {
                          'requirementIds': <int>[],
                          'importFromJira': false,
                        });
                        if (success && context.mounted) Navigator.pop(context);
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Tạo lại'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _Section(title: 'Giới thiệu', value: detail['introduction']),
              _Section(title: 'Phạm vi', value: detail['scope']),
              _Section(
                  title: 'Bối cảnh sản phẩm',
                  value: detail['productPerspective']),
              _Section(title: 'Nhóm người dùng', value: detail['userClasses']),
              _Section(
                  title: 'Môi trường vận hành',
                  value: detail['operatingEnvironment']),
            ],
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _showCreateOptions(BuildContext context, WidgetRef ref) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_document),
              title: const Text('Tạo thủ công'),
              onTap: () => Navigator.pop(context, 'manual'),
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome),
              title: const Text('Tạo bằng AI'),
              onTap: () => Navigator.pop(context, 'ai'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'ai') {
      await _showAiForm(context, ref);
    } else {
      await _showCreateForm(context, ref);
    }
  }

  Future<void> _showCreateForm(
    BuildContext context,
    WidgetRef ref, {
    JsonMap? existing,
  }) async {
    final title = TextEditingController(
      text: existing?['documentTitle']?.toString() ?? '',
    );
    final version = TextEditingController(
      text: existing?['version']?.toString() ?? '1.0',
    );
    final introduction = TextEditingController(
      text: existing?['introduction']?.toString() ?? '',
    );
    final scope = TextEditingController(
      text: existing?['scope']?.toString() ?? '',
    );
    final key = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
        ),
        child: Form(
          key: key,
          child: Column(
            children: [
              TextFormField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Tên tài liệu'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: version,
                decoration: const InputDecoration(labelText: 'Phiên bản'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: introduction,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Giới thiệu'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: scope,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Phạm vi'),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () async {
                    if (!key.currentState!.validate()) return;
                    final data = {
                      'documentTitle': title.text.trim(),
                      'version': version.text.trim(),
                      'introduction': introduction.text.trim(),
                      'scope': scope.text.trim(),
                    };
                    final documentId = _intValue(existing?['documentId']);
                    final actions = ref.read(srsActionsProvider.notifier);
                    final success = documentId == null
                        ? await actions.generateSrs(group.groupCode, {
                            ...data,
                            'requirementIds': <int>[],
                            'importFromJira': false,
                          })
                        : await actions.updateSrs(
                            group.groupCode,
                            documentId,
                            data,
                          );
                    if (success && sheetContext.mounted) {
                      Navigator.pop(sheetContext);
                    }
                  },
                  child: Text(
                    existing == null ? 'Tạo tài liệu' : 'Lưu thay đổi',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    title.dispose();
    version.dispose();
    introduction.dispose();
    scope.dispose();
  }

  Future<void> _showAiForm(BuildContext context, WidgetRef ref) async {
    final requirements = await ref
        .read(requirementRepositoryProvider)
        .getGroupRequirements(group.groupCode);
    if (!context.mounted) return;
    final selected = <int>{};
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setState) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .7,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Chọn yêu cầu cho tài liệu AI',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: requirements.length,
                    itemBuilder: (context, index) {
                      final item = requirements[index];
                      final id = _intValue(item['requirementId']);
                      return CheckboxListTile(
                        value: id != null && selected.contains(id),
                        title: Text(
                          '${item['requirementCode'] ?? ''} · ${item['title'] ?? ''}',
                        ),
                        onChanged: id == null
                            ? null
                            : (checked) => setState(() {
                                  checked == true
                                      ? selected.add(id)
                                      : selected.remove(id);
                                }),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: selected.isEmpty
                          ? null
                          : () async {
                              final result = await ref
                                  .read(srsActionsProvider.notifier)
                                  .generateSrsWithAi(
                                group.groupCode,
                                {'requirementIds': selected.toList()},
                              );
                              if (result != null && sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                            },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Tạo bằng AI'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _shareHtml(
    BuildContext context,
    WidgetRef ref,
    int documentId,
  ) async {
    try {
      final html = await ref
          .read(srsRepositoryProvider)
          .downloadSrsHtml(group.groupCode, documentId);
      await _shareFile('srs-$documentId.html', utf8.encode(html));
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _shareDoc(
    BuildContext context,
    WidgetRef ref,
    int documentId,
  ) async {
    try {
      final bytes = await ref
          .read(srsRepositoryProvider)
          .downloadSrsDoc(group.groupCode, documentId);
      await _shareFile('srs-$documentId.doc', bytes);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _shareMemberDocument(
    BuildContext context,
    WidgetRef ref,
    int documentId,
  ) async {
    try {
      final bytes = await ref
          .read(srsRepositoryProvider)
          .downloadMemberSrsDocument(documentId);
      await _shareFile('srs-$documentId.doc', bytes);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _shareFile(String name, List<int> bytes) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}${Platform.pathSeparator}$name');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)]),
    );
  }

  void _showError(BuildContext context, Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString())),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.value});

  final String title;
  final dynamic value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(value?.toString().trim().isNotEmpty == true
                ? value.toString()
                : '-'),
          ],
        ),
      );
}

int? _intValue(dynamic value) => switch (value) {
      int number => number,
      num number => number.toInt(),
      String text => int.tryParse(text),
      _ => null,
    };

String? _required(String? value) =>
    value == null || value.trim().isEmpty ? 'Trường này là bắt buộc' : null;
