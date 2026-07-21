import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/student_profile.dart';
import '../../../presentation/widgets/async_state_view.dart';
import '../providers/profile_actions.dart';
import '../providers/profile_provider.dart';
import '../../../../../core/validation/form_validators.dart';

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(studentProfileProvider);
    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AsyncErrorView(
        error: error,
        onRetry: () => ref.invalidate(studentProfileProvider),
      ),
      data: (data) => RefreshIndicator(
        onRefresh: () => ref.refresh(studentProfileProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 44,
              child: Text(
                data.fullName.isEmpty
                    ? '?'
                    : data.fullName.substring(0, 1).toUpperCase(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              data.fullName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(data.email, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                      title: const Text('Mã sinh viên'),
                      trailing: Text(data.studentCode)),
                  ListTile(
                      title: const Text('Số điện thoại'),
                      trailing: Text(_value(data.phone))),
                  ListTile(
                      title: const Text('GitHub'),
                      trailing: Text(_value(data.githubUsername))),
                  ListTile(
                      title: const Text('Jira'),
                      trailing: Text(_value(data.jiraAccountId))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: () => _editProfile(context, data),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Chỉnh sửa hồ sơ'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editProfile(
    BuildContext context,
    StudentProfile profile,
  ) async {
    final phone = TextEditingController(text: profile.phone);
    final github = TextEditingController(text: profile.githubUsername);
    final jira = TextEditingController(text: profile.jiraAccountId);
    final formKey = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Consumer(
        builder: (context, sheetRef, _) {
          final actionState = sheetRef.watch(profileActionsProvider);
          final isSaving = actionState.isLoading;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              0,
              24,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Chỉnh sửa hồ sơ',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: 'Số điện thoại'),
                    validator: (value) => FormValidators.vietnamPhone(
                      value,
                      isRequired: false,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: github,
                    decoration:
                        const InputDecoration(labelText: 'GitHub username'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: jira,
                    decoration:
                        const InputDecoration(labelText: 'Jira account ID'),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              final success = await sheetRef
                                  .read(profileActionsProvider.notifier)
                                  .updateProfile(
                                    phone: FormValidators.normalizePhone(
                                        phone.text),
                                    githubUsername: github.text,
                                    jiraAccountId: jira.text,
                                  );
                              if (success && sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              } else if (sheetContext.mounted) {
                                final error =
                                    sheetRef.read(profileActionsProvider).error;
                                ScaffoldMessenger.of(sheetContext).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      error?.toString() ??
                                          'Không thể cập nhật hồ sơ. Vui lòng thử lại.',
                                    ),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            },
                      child: isSaving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Lưu thay đổi'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    phone.dispose();
    github.dispose();
    jira.dispose();
  }

  static String _value(String value) => value.isEmpty ? '-' : value;
}
