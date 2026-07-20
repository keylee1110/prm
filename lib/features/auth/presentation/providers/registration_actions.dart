import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';

final registrationActionsProvider =
    StateNotifierProvider<RegistrationActions, AsyncValue<void>>((ref) {
  return RegistrationActions(ref.read(authRepositoryProvider));
});

class RegistrationActions extends StateNotifier<AsyncValue<void>> {
  RegistrationActions(this._repository) : super(const AsyncData(null));

  final AuthRepository _repository;

  Future<bool> registerStudent({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    String? studentCode,
    String? githubUsername,
    String? jiraAccountId,
  }) =>
      _run(
        () => _repository.registerStudent(
          email: email,
          password: password,
          fullName: fullName,
          phone: phone,
          studentCode: studentCode,
          githubUsername: githubUsername,
          jiraAccountId: jiraAccountId,
        ),
      );

  Future<bool> registerLecturer({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) =>
      _run(
        () => _repository.registerLecturer(
          email: email,
          password: password,
          fullName: fullName,
          phone: phone,
        ),
      );

  Future<bool> _run(Future<void> Function() operation) async {
    state = const AsyncLoading();
    try {
      await operation();
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
