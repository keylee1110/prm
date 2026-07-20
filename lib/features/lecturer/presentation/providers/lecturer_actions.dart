import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/lecturer_models.dart';
import '../../data/repository/lecturer_repository.dart';
import 'lecturer_provider.dart' as lecturer;

final lecturerActionsProvider =
    StateNotifierProvider<LecturerActions, AsyncValue<void>>((ref) {
  return LecturerActions(ref);
});

class LecturerActions extends StateNotifier<AsyncValue<void>> {
  LecturerActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  LecturerRepository get _repository => _ref.read(lecturerRepositoryProvider);

  Future<bool> updateGroup(String groupCode, JsonMap data) => _run(
        () => _repository.updateGroup(groupCode, data),
        groupCode,
      );

  Future<bool> addGroupMembers(
    String groupCode,
    List<String> studentIdentifiers,
  ) =>
      _run(
        () => _repository.addGroupMembers(groupCode, studentIdentifiers),
        groupCode,
      );

  Future<bool> removeGroupMember(
    String groupCode,
    String studentIdentifier,
  ) =>
      _run(
        () => _repository.removeGroupMember(groupCode, studentIdentifier),
        groupCode,
      );

  Future<bool> _run(
    Future<dynamic> Function() operation,
    String groupCode,
  ) async {
    state = const AsyncLoading();
    try {
      await operation();
      _ref.invalidate(lecturer.lecturerGroupsProvider);
      _ref.invalidate(lecturer.lecturerGroupContextProvider(groupCode));
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
