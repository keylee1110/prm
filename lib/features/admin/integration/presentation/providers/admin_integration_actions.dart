import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repository/admin_integration_repository.dart';
import 'admin_integration_provider.dart';

final adminIntegrationActionsProvider =
    StateNotifierProvider<AdminIntegrationActions, AsyncValue<void>>((ref) {
  return AdminIntegrationActions(ref);
});

class AdminIntegrationActions extends StateNotifier<AsyncValue<void>> {
  AdminIntegrationActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  Future<bool> testIntegration(String type) async {
    state = const AsyncLoading();
    try {
      await _ref.read(adminIntegrationRepositoryProvider).testIntegration(type);
      _ref.invalidate(adminIntegrationsProvider);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
