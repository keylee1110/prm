import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/json_map.dart';
import '../../../group/presentation/providers/admin_group_provider.dart';
import '../../../integration/presentation/providers/admin_integration_provider.dart';
import '../../data/repository/admin_project_repository.dart';
import 'admin_project_provider.dart';

final adminProjectActionsProvider =
    StateNotifierProvider<AdminProjectActions, AsyncValue<void>>((ref) {
  return AdminProjectActions(ref);
});

class AdminProjectActions extends StateNotifier<AsyncValue<void>> {
  AdminProjectActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  Future<bool> deleteProject(String groupCode) async {
    return _run(
      () => _ref.read(adminProjectRepositoryProvider).deleteProject(groupCode),
    );
  }

  Future<bool> updateGithub(String groupCode, JsonMap data) async {
    return _run(
      () => _ref
          .read(adminProjectRepositoryProvider)
          .updateGithub(groupCode, data),
    );
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    try {
      await action();
      _ref.invalidate(adminProjectsProvider);
      _ref.invalidate(adminGroupsProvider);
      _ref.invalidate(adminIntegrationsProvider);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
