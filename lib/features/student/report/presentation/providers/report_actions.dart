import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/student_models.dart';
import '../../data/repository/report_repository.dart';
import 'report_provider.dart' as report;

final reportActionsProvider =
    StateNotifierProvider<ReportActions, AsyncValue<void>>((ref) {
  return ReportActions(ref);
});

class ReportActions extends StateNotifier<AsyncValue<void>> {
  ReportActions(this._ref) : super(const AsyncData(null));

  final Ref _ref;

  ReportRepository get _repository => _ref.read(reportRepositoryProvider);

  Future<bool> createProgressReport(String groupCode, JsonMap data) async {
    state = const AsyncLoading();
    try {
      await _repository.createProgressReport(groupCode, data);
      _ref.invalidate(report.progressReportsProvider(groupCode));
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
