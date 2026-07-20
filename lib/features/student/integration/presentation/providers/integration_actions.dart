import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repository/integration_repository.dart';
import '../../../requirement/presentation/providers/requirement_provider.dart'
    as requirement;
import '../../../task/presentation/providers/task_provider.dart' as task;
import 'integration_provider.dart' as integration;

final integrationActionsProvider =
    StateNotifierProvider<IntegrationActions, AsyncValue<void>>((ref) {
  return IntegrationActions(ref);
});

class IntegrationActions extends StateNotifier<AsyncValue<void>> {
  IntegrationActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  IntegrationRepository get _repository =>
      _ref.read(integrationRepositoryProvider);

  Future<bool> syncIssues(String groupCode) async {
    state = const AsyncLoading();
    try {
      await _repository.syncGroupIssues(groupCode);
      _ref.invalidate(integration.groupIssuesProvider(groupCode));
      _ref.invalidate(integration.issueSyncStatusProvider(groupCode));
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<bool> syncGroupToJira(String groupCode) async {
    state = const AsyncLoading();
    try {
      await _repository.syncGroupToJira(groupCode);
      _ref.invalidate(integration.groupIssuesProvider(groupCode));
      _ref.invalidate(integration.issueSyncStatusProvider(groupCode));
      _ref.invalidate(task.groupTasksProvider(groupCode));
      _ref.invalidate(requirement.groupRequirementsProvider(groupCode));
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
