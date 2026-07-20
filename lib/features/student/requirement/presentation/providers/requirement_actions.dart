import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/json_map.dart';
import '../../data/repository/requirement_repository.dart';
import 'requirement_provider.dart' as requirement;

final requirementActionsProvider =
    StateNotifierProvider<RequirementActions, AsyncValue<void>>((ref) {
  return RequirementActions(ref);
});

class RequirementActions extends StateNotifier<AsyncValue<void>> {
  RequirementActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  RequirementRepository get _repository =>
      _ref.read(requirementRepositoryProvider);

  Future<bool> saveRequirement(
    String groupCode,
    JsonMap data, {
    int? requirementId,
  }) =>
      _run(
        () => requirementId == null
            ? _repository.createRequirement(groupCode, data)
            : _repository.updateRequirement(groupCode, requirementId, data),
        groupCode,
      );

  Future<bool> deleteRequirement(String groupCode, int requirementId) => _run(
        () => _repository.deleteRequirement(groupCode, requirementId),
        groupCode,
      );

  Future<bool> importRequirements(String groupCode) => _run(
        () => _repository.importRequirements(groupCode),
        groupCode,
      );

  Future<bool> reorderRequirements(
    String groupCode,
    List<JsonMap> items,
  ) =>
      _run(
        () => _repository.reorderRequirements(groupCode, items),
        groupCode,
      );

  Future<bool> _run(
    Future<dynamic> Function() operation,
    String groupCode,
  ) async {
    state = const AsyncLoading();
    try {
      await operation();
      _ref.invalidate(requirement.groupRequirementsProvider(groupCode));
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
