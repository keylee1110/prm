import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/lecturer_models.dart';
import '../../data/repository/lecturer_repository.dart';

final lecturerProfileProvider = FutureProvider<LecturerProfile>((ref) {
  return ref.read(lecturerRepositoryProvider).getProfile();
});

final lecturerGroupsProvider = FutureProvider<List<LecturerGroup>>((ref) {
  return ref.read(lecturerRepositoryProvider).getGroups();
});

final lecturerGroupContextProvider =
    FutureProvider.family<LecturerGroupContext, String>((ref, groupCode) async {
  final repository = ref.read(lecturerRepositoryProvider);
  final results = await Future.wait<dynamic>([
    repository.getGroup(groupCode),
    repository.getGroupMembers(groupCode),
    repository.getGroupTasks(groupCode),
    repository.getGroupRequirements(groupCode),
  ]);
  return LecturerGroupContext(
    group: results[0] as LecturerGroup,
    members: results[1] as List<LecturerMember>,
    tasks: results[2] as List<LecturerTask>,
    requirements: results[3] as List<LecturerRequirement>,
  );
});

final lecturerReportsProvider =
    FutureProvider.family<List<LecturerProgressReport>, String>(
        (ref, groupCode) {
  return ref.read(lecturerRepositoryProvider).getProgressReports(groupCode);
});

final lecturerCommitStatisticsProvider =
    FutureProvider.family<LecturerCommitStatistics, String>((ref, groupCode) {
  return ref.read(lecturerRepositoryProvider).getCommitStatistics(groupCode);
});
