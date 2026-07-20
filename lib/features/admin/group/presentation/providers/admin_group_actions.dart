import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repository/admin_group_repository.dart';
import 'admin_group_provider.dart';

final adminGroupActionsProvider =
    StateNotifierProvider<AdminGroupActions, AsyncValue<void>>((ref) {
  return AdminGroupActions(ref);
});

class AdminGroupActions extends StateNotifier<AsyncValue<void>> {
  AdminGroupActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  Future<bool> clearMembers(String groupCode) async {
    state = const AsyncLoading();
    try {
      await _ref.read(adminGroupRepositoryProvider).clearMembers(groupCode);
      _ref.invalidate(adminGroupsProvider);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
