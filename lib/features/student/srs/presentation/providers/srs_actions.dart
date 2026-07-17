import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../../data/repository/srs_repository.dart';
import 'srs_provider.dart' as srs;

final srsActionsProvider =
    StateNotifierProvider<SrsActions, AsyncValue<void>>((ref) {
  return SrsActions(ref);
});

class SrsActions extends StateNotifier<AsyncValue<void>> {
  SrsActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  SrsRepository get _repository => _ref.read(srsRepositoryProvider);

  Future<bool> generateSrs(String groupCode, JsonMap data) => _run(
        () => _repository.generateSrsDocument(groupCode, data),
        groupCode,
      );

  Future<bool> updateSrs(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _run(
        () => _repository.updateSrsDocument(groupCode, documentId, data),
        groupCode,
      );

  Future<bool> regenerateSrs(
    String groupCode,
    int documentId,
    JsonMap data,
  ) =>
      _run(
        () => _repository.regenerateSrsDocument(groupCode, documentId, data),
        groupCode,
      );

  Future<JsonMap?> generateSrsWithAi(String groupCode, JsonMap data) async {
    state = const AsyncLoading();
    try {
      final result = await _repository.generateSrsDocumentAi(groupCode, data);
      _invalidateDocuments(groupCode);
      state = const AsyncData(null);
      return result;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<bool> _run(
    Future<dynamic> Function() operation,
    String groupCode,
  ) async {
    state = const AsyncLoading();
    try {
      await operation();
      _invalidateDocuments(groupCode);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  void _invalidateDocuments(String groupCode) {
    _ref.invalidate(srs.srsDocumentsProvider(groupCode));
  }
}
