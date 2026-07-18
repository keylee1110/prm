import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';

final changePasswordActionsProvider =
    StateNotifierProvider<ChangePasswordActions, AsyncValue<void>>((ref) {
  return ChangePasswordActions(ref);
});

class ChangePasswordActions extends StateNotifier<AsyncValue<void>> {
  ChangePasswordActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = const AsyncLoading();
    try {
      await _ref.read(authRepositoryProvider).changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
          );
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
