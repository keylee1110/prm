import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/json_map.dart';
import '../../data/repository/report_repository.dart';

final progressReportsProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref.read(reportRepositoryProvider).getProgressReports(groupCode);
});

class ProgressReportPreviewQuery {
  const ProgressReportPreviewQuery(this.groupCode, this.reportId);

  final String groupCode;
  final int reportId;

  @override
  bool operator ==(Object other) =>
      other is ProgressReportPreviewQuery &&
      other.groupCode == groupCode &&
      other.reportId == reportId;

  @override
  int get hashCode => Object.hash(groupCode, reportId);
}

final progressReportPreviewProvider =
    FutureProvider.family<String, ProgressReportPreviewQuery>((ref, query) {
  return ref
      .read(reportRepositoryProvider)
      .previewProgressReport(query.groupCode, query.reportId);
});
