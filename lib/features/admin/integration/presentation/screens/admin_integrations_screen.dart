import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../presentation/widgets/admin_resource_view.dart';
import '../providers/admin_integration_actions.dart';
import '../providers/admin_integration_provider.dart';

class AdminIntegrationsScreen extends ConsumerWidget {
  const AdminIntegrationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final action = ref.watch(adminIntegrationActionsProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: action.isLoading
                    ? null
                    : () => _test(context, ref, 'github'),
                icon: const Icon(Icons.code),
                label: const Text('Test GitHub'),
              ),
              OutlinedButton.icon(
                onPressed:
                    action.isLoading ? null : () => _test(context, ref, 'jira'),
                icon: const Icon(Icons.task_alt),
                label: const Text('Test Jira'),
              ),
            ],
          ),
        ),
        Expanded(
          child: AdminResourceView(
            value: ref.watch(adminIntegrationsProvider),
            onRefresh: () => ref.refresh(adminIntegrationsProvider.future),
            emptyText: 'Chưa có cấu hình tích hợp.',
            leading: (item) =>
                const CircleAvatar(child: Icon(Icons.hub_outlined)),
            title: (item) => adminText(
              item,
              'integrationType',
              fallback: adminText(item, 'type', fallback: 'Integration'),
            ),
            subtitle: (item) =>
                adminText(item, 'status', fallback: 'Chưa có trạng thái'),
          ),
        ),
      ],
    );
  }

  Future<void> _test(
    BuildContext context,
    WidgetRef ref,
    String type,
  ) async {
    final success = await ref
        .read(adminIntegrationActionsProvider.notifier)
        .testIntegration(type);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Kết nối ${type.toUpperCase()} thành công.'
              : 'Không thể kết nối ${type.toUpperCase()}.',
        ),
      ),
    );
  }
}
