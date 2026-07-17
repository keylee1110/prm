import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repository/profile_repository.dart';
import 'profile_provider.dart';

final profileActionsProvider =
    StateNotifierProvider<ProfileActions, AsyncValue<void>>((ref) {
  return ProfileActions(ref);
});

class ProfileActions extends StateNotifier<AsyncValue<void>> {
  ProfileActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  ProfileRepository get _repository => _ref.read(profileRepositoryProvider);

  Future<bool> updateProfile({
    required String phone,
    required String githubUsername,
    required String jiraAccountId,
  }) async {
    state = const AsyncLoading();
    try {
      await _repository.updateProfile(
        phone: phone,
        githubUsername: githubUsername,
        jiraAccountId: jiraAccountId,
      );
      _ref.invalidate(studentProfileProvider);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
