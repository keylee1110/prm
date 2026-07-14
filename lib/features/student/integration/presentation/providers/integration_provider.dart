import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:jgms_mobile/features/student/data/models/student_models.dart';
import 'package:jgms_mobile/features/student/integration/data/repository/integration_repository.dart';

final groupIssuesProvider =
    FutureProvider.family<List<JsonMap>, String>((ref, groupCode) {
  return ref.read(integrationRepositoryProvider).getGroupIssues(groupCode);
});

final issueSyncStatusProvider =
    FutureProvider.family<JsonMap, String>((ref, groupCode) {
  return ref.read(integrationRepositoryProvider).getIssueSyncStatus(groupCode);
});

class CommitStatisticsQuery {
  const CommitStatisticsQuery(this.groupCode, {this.startDate, this.endDate});

  final String groupCode;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  bool operator ==(Object other) =>
      other is CommitStatisticsQuery &&
      other.groupCode == groupCode &&
      other.startDate == startDate &&
      other.endDate == endDate;

  @override
  int get hashCode => Object.hash(groupCode, startDate, endDate);
}

final groupCommitStatisticsProvider =
    FutureProvider.family<JsonMap, CommitStatisticsQuery>((ref, query) {
  return ref.read(integrationRepositoryProvider).getGroupCommitStatistics(
        query.groupCode,
        startDate: query.startDate,
        endDate: query.endDate,
      );
});
